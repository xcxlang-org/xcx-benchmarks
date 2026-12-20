# JSON parsing and rendering for the native SH runner. No process orchestration.
def keys_for($kind; $bench):
  if $kind=="main" then ["fib","lcg","sieve","json"]
  elif $kind=="func" then ["cross_func","inline_arith","array_alloc"]
  else [$bench] end;
def stats:
  . as $all | map(select(type=="number")) | sort as $v | ($v|length) as $n |
  if $n==0 then {count:($all|length),kind:"not_available"}
  else ($v|add)/$n as $mean |
    (if $n>1 then ($v|map(pow(.-$mean;2))|add)/($n-1)|sqrt else null end) as $sd |
    {count:$n,mean_ms:$mean,median_ms:(if $n%2==1 then $v[($n/2|floor)] else ($v[$n/2-1]+$v[$n/2])/2 end),
     min_ms:$v[0],max_ms:$v[-1],stdev_ms:$sd,cv:(if $mean>0 and $sd!=null then $sd/$mean else null end)} end;
def geometric:
  map(log) as $logs | (($logs|add)/($logs|length)) | exp;
def patterns($kind; $bench):
  "(?<n>[0-9]+(?:[.,][0-9]*)?(?:[eE][+-]?[0-9]+)?)" as $n |
  if $kind=="main" then {fib:("fib\\(30\\):\\s*"+$n+"\\s*ms"),
    lcg:("lcg\\(100m\\):\\s*"+$n+"\\s*ms"),sieve:("sieve:\\s*"+$n+"\\s*ms"),json:("json:\\s*"+$n+"\\s*ms")}
  elif $kind=="func" then {cross_func:("cross_func(?: 1M)?:\\s*"+$n+"\\s*ms"),
    inline_arith:("inline_arith(?: 1M)?:\\s*"+$n+"\\s*ms"),array_alloc:("array_alloc(?:_1m)?:\\s*"+$n+"\\s*ms")}
  elif $kind=="loop" then {($bench):("\\[\\d+\\]\\s+[^:]+:\\s*"+$n+"\\s*ms")}
  else {($bench):("Avg ms/req:\\s*"+$n)} end;
def parse_metrics($cfg; $ctx; $text):
  patterns($cfg.suites[$ctx.suite].kind;$ctx.bench) | to_entries |
  map(. as $p |
    ([try ($text|capture($p.value;"i")|.n|gsub(",";".")|tonumber) catch null][0] // null) as $value |
    {key:$p.key,value:
      (if ($value|type)=="number" and ($value|isfinite) and $value>=0 then $value
       elif $p.key=="json" and ($cfg.languages[$ctx.language].json_stdlib|not)
         and ($text|test("json:\\s*N/A|BRAK W STDLIB|Penalty Applied";"i")) then "N/A"
       else error("Missing or invalid timing: "+$p.key) end)}) | from_entries;
def case_result($cfg;$ctx;$samples):
  $cfg.suites[$ctx.suite].kind as $kind |
  keys_for($kind;$ctx.name) as $keys |
  reduce $keys[] as $key
    ({name:$ctx.name,status:$ctx.status,error:($ctx.error//null),samples:$samples,statistics:{},metrics:{}};
     [$samples[]|select(.discarded==false and .status=="completed")|.metrics[$key]] as $v |
     .statistics[$key]=($v|stats) |
     .metrics[$key]=(if $ctx.status=="completed" and ($v|length)==$ctx.runs
       then if ($v[0]|type)=="number" then ($v|add)/($v|length) else "N/A" end else null end));
def suite_result($cfg;$name;$entries):
  $cfg.suites[$name] as $suite |
  (if $suite.kind=="main" then [$entries[]|select($cfg.languages[.language].json_stdlib)|
     .metrics as $m | select([$m.fib,$m.lcg,$m.sieve,$m.json]|all(type=="number" and .>0)) |
     $m.json/([$m.fib,$m.lcg,$m.sieve]|geometric)] else [] end) as $ratios |
  (if ($ratios|length)>0 then ($ratios|stats|.median_ms) else null end) as $baseline |
  (if $suite.kind=="main" then ["fib","lcg","sieve","json"]
   elif $suite.kind=="func" then ["cross_func","inline_arith","array_alloc"] else $suite.bench_files end) as $keys |
  $entries|map(. as $entry | .reported_metrics=(.metrics//{}) | .json_penalty=false |
    if $suite.kind=="main" and ($cfg.languages[.language].json_stdlib|not)
    then .reported_metrics.json=null |
      if $baseline!=null and ([$entry.metrics.fib,$entry.metrics.lcg,$entry.metrics.sieve]|all(type=="number" and .>0))
      then .reported_metrics.json=([$entry.metrics.fib,$entry.metrics.lcg,$entry.metrics.sieve]|geometric)*$baseline*$cfg.json_penalty_multiplier |
           .json_penalty=true else . end
    else . end |
    .reported_metrics as $m |
    .aggregate=(if [$keys[]|$m[.]]|all(type=="number" and .>0)
      then if $suite.kind=="loop" then [$keys[]|$m[.]]|add else [$keys[]|$m[.]]|geometric end
      else null end)) as $languages |
  {name:$name,status:(if $languages|any(.status!="completed") then "failed" else "completed" end),
   kind:$suite.kind,keys:$keys,languages:$languages,json_baseline_ratio:$baseline};
def fmt:
  if type!="number" then "N/A" else ((.*1000|round)/1000|tostring) end;
def markdown:
  . as $report | .suites[] | . as $suite |
  (.languages|sort_by(.aggregate==null,.aggregate,.language)) as $rows |
  ([$rows[]|select(.aggregate!=null)|.aggregate]|min) as $fastest |
  "\n### \(.name) (bench v\($report.bench_version))",
  ("| Rank | Language | Category | "+(.keys|join(" (ms) | "))+" (ms) | Aggregate (ms) | Relative |"),
  ("| "+([range(0;(.keys|length)+5)|"---"]|join(" | "))+" |"),
  ($rows|to_entries[]|.key as $rank|.value as $row |
    "| \($rank+1) | \($row.language) | \($row.category) | "+
    ([$suite.keys[]|. as $key|($row.reported_metrics[$key]|fmt)+(if $row.json_penalty and $key=="json" then "*" else "" end)]|join(" | "))+
    " | "+($row.aggregate|fmt)+" | "+(if $row.aggregate!=null and $fastest!=null and $fastest>0
      then (($row.aggregate/$fastest*100|round)/100|tostring)+"x" else "N/A" end)+" |"),
  (if .kind=="main" then "`*` = calculated stdlib JSON penalty, not a measured parsing time." else empty end);

$config[0] as $cfg |
if $mode=="parse" then parse_metrics($cfg;$context;$text)
elif $mode=="case" then case_result($cfg;$context;$payload)
elif $mode=="entry" then $context + {benchmarks:$payload,metrics:(reduce $payload[] as $b ({};. + $b.metrics))}
elif $mode=="report" then
  $context + {suites:[$context.suite_names[] as $name |
    suite_result($cfg;$name;[$payload[]|select(.suite==$name)|del(.suite)])]} | del(.suite_names)
elif $mode=="markdown" then $payload[0]|markdown
elif $mode=="stats" then $context.values|stats
else error("Unknown format mode") end
