#!/bin/sh
# Native POSIX runner: jq for data, GNU timeout for process groups, flock for locking.
set -eu
set -f
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
caller_dir=$(pwd -P)
config=$script_dir/benchmark-config.json
formatter=$script_dir/runner-format.jq
selected_languages= verbose_languages= categories= requested=
runs_override= discard_override= timeout_override= output=
compile_timeout=300 dry_run=false skip_compile=false newest=false no_jit=false
work= active_pid= lang_open=false case_open=false failed=0
usage() {
    cat <<'HELP'
XCX benchmarks - standalone POSIX shell runner
  sh ./run_bench.sh list | check | main | loop | func_arith | all
  sh ./run_bench.sh main --languages xcx node c cpp --runs 30 --discard 0
Options: --languages LANG... --verbose LANG... --only-jit --only-aot
  --only-interpreted --runs N --discard N (--warmup: alias) --skip-compile
  --timeout SECONDS --compile-timeout SECONDS --output FILE --dry-run
  --newest --xcx-no-jit --version --help
Requires jq 1.6+, GNU timeout (or gtimeout), flock, awk, and SHA-256 tooling.
Python is needed only when Python itself is selected as a benchmark target.
HELP
}
log() { printf '%s\n' "$*" >&2; }
die() { log "Runner error: $*"; exit 2; }
if [ "$#" -eq 0 ]; then usage; exit 0; fi
case "$1" in --help|-h) usage; exit 0;; esac
command -v jq >/dev/null 2>&1 || die 'jq 1.6+ is required'
original_arguments=$(jq -nc --args '$ARGS.positional' -- "$@")
canonical() {
    jq -er --arg name "$1" '.languages|keys_unsorted[]|select(ascii_downcase==($name|ascii_downcase))' "$config"
}
while [ "$#" -gt 0 ]; do
    case "$1" in
        --help|-h) usage; exit 0;;
        --version) jq -r '.bench_version' "$config"; exit 0;;
        --languages|--only-lang|--verbose)
            group=$1; shift; count=0
            while [ "$#" -gt 0 ]; do
                case "$1" in -*) break;; esac
                name=$(canonical "$1") || die "Unknown language: $1"
                if [ "$group" = --verbose ]; then verbose_languages="$verbose_languages $name"
                else selected_languages="$selected_languages $name"; fi
                count=$((count+1)); shift
            done
            [ "$count" -gt 0 ] || die "$group requires languages"
            continue;;
        --runs|--discard|--warmup|--timeout|--compile-timeout|--output|-o)
            flag=$1
            [ "$#" -ge 2 ] || die "Missing value after $flag"
            value=$2
            case "$flag" in
                --output|-o) output=$value;;
                --runs|--discard|--warmup)
                    case "$value" in ''|*[!0-9]*) die "Invalid integer: $value";; esac
                    value=$(jq -nr --arg n "$value" '$n|tonumber')
                    [ "$value" -le 2147483647 ] || die 'Run count is too large'
                    if [ "$flag" = --runs ]; then [ "$value" -gt 0 ] || die '--runs must be positive'; runs_override=$value
                    else discard_override=$value; fi;;
                *)
                    jq -en --arg n "$value" '($n|tonumber) as $v | $v|isfinite and .>0' >/dev/null || die "Invalid timeout: $value"
                    if [ "$flag" = --timeout ]; then timeout_override=$value; else compile_timeout=$value; fi;;
            esac
            shift 2; continue;;
        --only-jit) categories="$categories jit";;
        --only-aot) categories="$categories aot";;
        --only-interpreted) categories="$categories int";;
        --dry-run) dry_run=true;;
        --skip-compile|--no-compile) skip_compile=true;;
        --newest|--newst) newest=true;;
        --xcx-no-jit) no_jit=true;;
        --force) log '--force cannot bypass an active OS lock.';;
        --) ;;
        -*) die "Unknown option: $1";;
        *) jq -e --arg name "$1" '.suites|has($name)' "$config" >/dev/null 2>&1 ||
               case "$1" in all|list|check) :;; *) die "Unknown suite: $1";; esac
           requested="$requested $1";;
    esac
    shift
done
[ -n "$requested" ] || { usage; exit 0; }
[ -n "$categories" ] || categories='int jit aot'
if [ "$no_jit" = true ]; then
    case " $selected_languages " in *" xcx "*) selected_languages="$selected_languages xcx-no-jit";; esac
fi
languages=
for name in $(jq -r '.languages|keys_unsorted[]' "$config"); do
    category=$(jq -r --arg l "$name" '.languages[$l].cat' "$config")
    case " $categories " in *" $category "*) :;; *) continue;; esac
    if [ -n "$selected_languages" ]; then case " $selected_languages " in *" $name "*) :;; *) continue;; esac; fi
    if jq -e --arg l "$name" '.languages[$l].optional==true' "$config" >/dev/null; then
        if [ "$no_jit" != true ]; then case " $selected_languages " in *" $name "*) :;; *) continue;; esac; fi
    fi
    languages="$languages $name"
done
timeout_command=
for candidate in timeout gtimeout; do
    if command -v "$candidate" >/dev/null 2>&1 && "$candidate" --version 2>/dev/null | grep 'GNU coreutils' >/dev/null; then timeout_command=$candidate; break; fi
done
resolve_tool() {
    rt_name=$1
    rt_override_name=$(jq -r --arg n "$rt_name" '.tool_overrides[$n]//empty' "$config")
    rt_override=
    if [ -n "$rt_override_name" ]; then rt_override=$(printenv "$rt_override_name" 2>/dev/null || :); fi
    if [ -n "$rt_override" ]; then rt_candidates=$(jq -nc --arg p "$rt_override" '[$p]')
    else rt_candidates=$(jq -c --arg n "$rt_name" '.tool_aliases[$n]//[$n]' "$config"); fi
    rt_count=$(printf '%s' "$rt_candidates"|jq 'length'); rt_index=0
    while [ "$rt_index" -lt "$rt_count" ]; do
        rt_candidate=$(printf '%s' "$rt_candidates"|jq -r --argjson i "$rt_index" '.[$i]'); rt_index=$((rt_index+1))
        rt_path=$(command -v "$rt_candidate" 2>/dev/null || :)
        [ -n "$rt_path" ] || continue
        if [ "$rt_name" = python ] || [ "$rt_name" = pypy ]; then
            [ -n "$timeout_command" ] || { log 'GNU timeout required for runtime probes'; return 1; }
            rt_identity=$("$timeout_command" -k 2 5 "$rt_path" -c 'import platform,sys; print(platform.python_implementation()); print(sys.version_info.major)' 9>&- 2>/dev/null | tr -d '\r') || continue
            rt_expected=CPython; [ "$rt_name" != pypy ] || rt_expected=PyPy
            [ "$rt_identity" = "$(printf '%s\n3' "$rt_expected")" ] || continue
        fi
        printf '%s\n' "$rt_path"; return 0
    done
    log "Required tool unavailable: $rt_name"; return 1
}
needed_tools() {
    jq -r --arg l "$1" --argjson skip "$skip_compile" --argjson newest "$newest" \
      --arg xcx "${XCX_NEWEST_EXE:-$script_dir/../xcx5.0a_workspace/target/release/xcx}" '
      [(.languages[$l].run[0]|select(startswith("@")|not)|if $newest and ($l|startswith("xcx")) then $xcx else . end),
       (if $l=="csharp" then "dotnet" else empty end),
       (if ($skip|not) and .compilers[$l]!=null then .compilers[$l][0] else empty end)]|unique[]' "$config"
}
case " $requested " in *" list "*)
    jq -r '.suite_order[] as $s|"\($s) : Benchmarks/\(.suites[$s].dir)"' "$config"
    printf 'Languages:%s\n' "$languages";;
esac
case " $requested " in *" check "*)
    for lang in $languages; do
        ok=true
        for tool in $(needed_tools "$lang"); do resolve_tool "$tool" >/dev/null || ok=false; done
        if [ "$ok" = true ]; then printf '[ OK ] %s\n' "$lang"; else printf '[MISS] %s\n' "$lang"; failed=1; fi
    done
    [ "$failed" -eq 0 ] || exit 1;;
esac
suites=
for name in $requested; do
    case "$name" in check|list) continue;; esac
    case " $suites " in *" $name "*) :;; *) suites="$suites $name";; esac
done
case " $suites " in *" all "*)
    [ "$(printf '%s\n' $suites | wc -l | tr -d ' ')" -eq 1 ] || die 'Do not combine all with named suites'
    suites=
    for name in $(jq -r '.suite_order[]' "$config"); do
        directory=$(jq -r --arg s "$name" '.suites[$s].dir' "$config")
        if [ -d "$script_dir/Benchmarks/$directory" ]; then suites="$suites $name"; else log "Skipping absent suite: $name"; fi
    done;;
esac
[ -n "$suites" ] || exit 0
source_file() {
    sf_stem=$current_bench
    case "$current_lang" in
        java) sf_stem=$(jq -r --arg s "$current_suite" --arg b "$current_bench" '.suites[$s].java_class[$b]//$b' "$config");;
        gleam) sf_stem=src/$(jq -r --arg s "$current_suite" --arg b "$current_bench" '.suites[$s].gleam_module[$b]//$b' "$config");;
    esac
    sf_ext=$(jq -r --arg l "$current_lang" '.languages[$l].ext' "$config")
    printf '%s/%s.%s\n' "$lang_dir" "$sf_stem" "$sf_ext"
}
build_plan() {
    bp_source=$(source_file); bp_project=$lang_dir/.bench_build/$current_bench/$current_bench.csproj
    jq -c --arg s "$current_suite" --arg l "$current_lang" --arg b "$current_bench" --arg src "$bp_source" \
       --arg cwd "$lang_dir" --arg project "$bp_project" --arg os "$(uname -s)" '
      .suites[$s] as $suite |
      if $l=="csharp" then ["dotnet","build",$project,"-c","Release","-o",($cwd+"/.bench_build/"+$b+"/out"),
        "-p:UseAppHost=false","-p:UseSharedCompilation=false","--disable-build-servers"]
      elif $l=="gleam" then ["gleam","build"]
      elif $l=="java" then ["javac",($src|split("/")|last)]
      elif $l=="erlang" then ["erlc","-o",$cwd,
        (if ($suite.erlang_module[$b]//$b)!=$b then $cwd+"/.bench_build/"+$suite.erlang_module[$b]+".erl" else $src end)]
      else (.compile_overrides[$suite.dir][$l]//.compilers[$l]) |
        map(gsub("\\{src\\}";($src|split("/")|last))|gsub("\\{out\\}";$b)) |
        if $os=="Darwin" and ($l=="c" or $l=="cpp") then map(select(.!="-static")) else . end end' "$config"
}
if [ "$dry_run" = true ]; then
    for current_suite in $suites; do
        directory=$(jq -r --arg s "$current_suite" '.suites[$s].dir' "$config"); enabled=0
        for current_lang in $languages; do
            folder=$current_lang; [ "$folder" != xcx-no-jit ] || folder=xcx
            lang_dir=$script_dir/Benchmarks/$directory/$folder
            [ -d "$lang_dir" ] || continue
            enabled=$((enabled+1))
            base=$(jq -c --arg s "$current_suite" --arg l "$current_lang" '
              .suites[$s].lang_runs[$l]//.suites[$s].runs[.languages[$l].cat]' "$config")
            runs=${runs_override:-$(printf '%s' "$base"|jq '.[0]')}
            discard=${discard_override:-$(printf '%s' "$base"|jq '.[1]')}
            log "[$current_suite/$current_lang] $runs measured, $discard discarded fresh-process runs"
            for current_bench in $(jq -r --arg s "$current_suite" '.suites[$s].bench_files[]' "$config"); do
                log "[source] $(source_file)"
                if [ "$skip_compile" = false ] && jq -e --arg l "$current_lang" '.compilers[$l]!=null or $l=="csharp" or $l=="gleam"' "$config" >/dev/null; then log "[build] $(build_plan)"; fi
            done
        done
        [ "$enabled" -gt 0 ] || die "No matching source directories for $current_suite"
    done
    exit 0
fi
[ -n "$timeout_command" ] || die 'GNU timeout or gtimeout is required'
command -v flock >/dev/null 2>&1 || die 'flock is required'
if command -v sha256sum >/dev/null 2>&1; then hash_command=sha256sum
elif command -v shasum >/dev/null 2>&1; then hash_command=shasum
else die 'sha256sum or shasum is required'; fi
hash_file() {
    if [ "$hash_command" = sha256sum ]; then sha256sum <"$1"; else shasum -a 256 <"$1"; fi | awk '{print $1}'
}
exec 9>>"$script_dir/.bench_lock"
flock -n 9 || die 'Another benchmark runner holds the OS lock'
work_parent=$(CDPATH= cd -- "${TMPDIR:-/tmp}" && pwd -P)
work=$(mktemp -d "$work_parent/xcx-bench.XXXXXX")
: >"$work/entries.ndjson"; : >"$work/empty"
format() {
    jq -nr --arg mode "$1" --argjson context "$2" --slurpfile config "$config" \
       --slurpfile payload "$3" --rawfile text "$4" -f "$formatter"
}
now() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
write_report() {
    format report "$(cat "$work/base.json")" "$work/entries.ndjson" "$work/empty" >"$work/report.json"
    cp "$work/report.json" "$output.tmp.$$"
    mv -f "$output.tmp.$$" "$output"
}
finalize_case() {
    fc_context=$(jq -nc --arg suite "$current_suite" --arg name "$current_bench" --arg status "$1" --arg error "${2:-}" \
        --argjson runs "$runs" '{suite:$suite,name:$name,status:$status,error:(if $error=="" then null else $error end),runs:$runs}')
    format case "$fc_context" "$work/samples.ndjson" "$work/empty" >"$work/case.json" || return 1
    jq -c . "$work/case.json" >>"$work/cases.ndjson"; case_open=false
}
finalize_lang() {
    fl_context=$(jq -nc --arg suite "$current_suite" --arg language "$current_lang" --arg category "$category" --arg status "$1" \
      --arg error "${2:-}" --argjson runs "$runs" --argjson discard "$discard" \
      --slurpfile builds "$work/builds.ndjson" --slurpfile tools "$work/tools.ndjson" --slurpfile hashes "$work/hashes.ndjson" \
      '{suite:$suite,language:$language,category:$category,status:$status,error:(if $error=="" then null else $error end),
        measured_runs:$runs,discarded_runs:$discard,compilation:$builds,
        toolchains:($tools|map({key:.name,value:.result})|from_entries),source_sha256:($hashes|from_entries)}')
    format entry "$fl_context" "$work/cases.ndjson" "$work/empty" >"$work/entry.json" || return 1
    jq -c . "$work/entry.json" >>"$work/entries.ndjson"; lang_open=false
    jq -r '.benchmarks[]|.statistics|to_entries[]|
        if .value.mean_ms==0 then "[WARN] "+.key+": zero-only timings; timer resolution insufficient"
        elif (.value.cv//0)>0.10 then "[WARN] "+.key+": sample standard deviation exceeds 10% of mean" else empty end' "$work/entry.json" >&2
}
finish() {
    finish_code=$1; trap - 0 INT TERM HUP
    if [ -n "$active_pid" ]; then
        kill -TERM -- "-$active_pid" 2>/dev/null || kill -TERM "$active_pid" 2>/dev/null || :
        kill -KILL -- "-$active_pid" 2>/dev/null || :
        wait "$active_pid" 2>/dev/null || :
    fi
    if [ "$finish_code" -eq 130 ]; then finish_status=interrupted
    elif [ "$finish_code" -eq 0 ]; then finish_status=completed; else finish_status=failed; fi
    if [ "$case_open" = true ]; then finalize_case "$finish_status" 'Case did not complete' || :; fi
    if [ "$lang_open" = true ]; then finalize_lang "$finish_status" 'Language did not complete' || :; fi
    if [ -f "$work/base.json" ] && [ -n "$output" ]; then
        jq --arg status "$finish_status" --arg end "$(now)" '.status=$status|.finished_at=$end' "$work/base.json" >"$work/base.next"
        mv "$work/base.next" "$work/base.json"; write_report || log 'Could not save final JSON report'
        log "JSON report: $output"
    fi
    case "$work" in "$work_parent"/xcx-bench.*) rm -rf -- "$work";; esac
    exit "$finish_code"
}
trap 'finish $?' 0
trap 'finish 130' INT TERM HUP
if [ -z "$output" ]; then output=$script_dir/results/$(date -u '+%Y%m%dT%H%M%SZ')_$$.json
else case "$output" in /*) :;; *) output=$caller_dir/$output;; esac; fi
mkdir -p "$(dirname -- "$output")"
(set -C; : >"$output") 2>/dev/null || die "Report exists or cannot be created: $output"
suite_json=$(jq -nc --args '$ARGS.positional' $suites)
jq -n --arg version "$(jq -r .bench_version "$config")" --arg start "$(now)" --arg os "$(uname -sr)" \
    --arg arch "$(uname -m)" --argjson suites "$suite_json" --argjson arguments "$original_arguments" --arg config_hash "$(hash_file "$config")" \
    '{schema_version:1,runner:"sh",bench_version:$version,started_at:$start,finished_at:null,status:"running",
      arguments:$arguments,config_sha256:$config_hash,environment:{os:$os,architecture:$arch,process_policy:"sequential fresh process per sample"},
      suite_names:$suites,suites:[],errors:[]}' >"$work/base.json"
write_report
run_native() {
    rn_command=$1; rn_timeout=$2; rn_cwd=$3
    jq -c '.[]' "$rn_command" >"$work/arguments.ndjson"
    set --
    while IFS= read -r rn_encoded; do
        rn_argument=$(printf '%s' "$rn_encoded"|jq -r .;printf x)
        rn_argument=${rn_argument%x}; rn_argument=${rn_argument%?}
        set -- "$@" "$rn_argument"
    done <"$work/arguments.ndjson"
    rn_start=$(date '+%s'); rn_error=
    (cd -- "$rn_cwd" && exec env MSBUILDDISABLENODEREUSE=1 DOTNET_CLI_TELEMETRY_OPTOUT=1 \
       "$timeout_command" -k 2 "$rn_timeout" "$@" 9>&-) >"$work/stdout" 2>"$work/stderr" &
    active_pid=$!
    if wait "$active_pid"; then rn_exit=0; else rn_exit=$?; fi
    active_pid=; rn_end=$(date '+%s')
    if [ "$rn_exit" -eq 124 ] || [ "$rn_exit" -eq 137 ]; then rn_error="timeout after $rn_timeout seconds"; fi
    jq -n --slurpfile command "$rn_command" --arg cwd "$rn_cwd" --argjson code "$rn_exit" --arg error "$rn_error" \
        --rawfile stdout "$work/stdout" --rawfile stderr "$work/stderr" --argjson wall "$((rn_end-rn_start))" \
        '{command:$command[0],cwd:$cwd,returncode:$code,stdout:$stdout,stderr:$stderr,elapsed_seconds:$wall,
          error:(if $error=="" then null else $error end)}' >"$work/process.json"
}
resolve_command() {
    rc_tool=$(jq -r '.[0]' "$1"); rc_path=$(resolve_tool "$rc_tool") || return 1
    jq --arg path "$rc_path" '.[0]=$path' "$1" >"$work/resolved.json"
    mv "$work/resolved.json" "$1"
}
build_language() {
    jq -e --arg l "$current_lang" '.compilers[$l]!=null or $l=="csharp" or $l=="gleam"' "$config" >/dev/null || return 0
    for current_bench in $(jq -r --arg s "$current_suite" '.suites[$s].bench_files[]' "$config"); do
        bl_source=$(source_file); [ -f "$bl_source" ] || { language_error="Missing source: $bl_source"; return 1; }
        if [ "$current_lang" = csharp ]; then
            bl_project=$lang_dir/.bench_build/$current_bench/$current_bench.csproj
            mkdir -p "$(dirname -- "$bl_project")" || return 1
            bl_xml=$(printf '%s' "$bl_source"|sed -e 's/&/\&amp;/g' -e 's/"/\&quot;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g')
            printf '<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net10.0</TargetFramework><EnableDefaultCompileItems>false</EnableDefaultCompileItems></PropertyGroup><ItemGroup><Compile Include="%s" /></ItemGroup></Project>\n' "$bl_xml" >"$bl_project"
        elif [ "$current_lang" = erlang ]; then
            bl_module=$(jq -r --arg s "$current_suite" --arg b "$current_bench" '.suites[$s].erlang_module[$b]//$b' "$config")
            if [ "$bl_module" != "$current_bench" ]; then mkdir -p "$lang_dir/.bench_build"; cp "$bl_source" "$lang_dir/.bench_build/$bl_module.erl"; fi
        fi
        build_plan >"$work/command.json"
        resolve_command "$work/command.json" || { language_error="Missing compiler for $current_lang"; return 1; }
        log "[BUILD] $current_lang $(jq -c . "$work/command.json")"
        run_native "$work/command.json" "$compile_timeout" "$lang_dir"
        jq -c . "$work/process.json" >>"$work/builds.ndjson"
        if [ "$rn_exit" -ne 0 ]; then language_error="Build failed: $current_lang/$current_bench (exit $rn_exit)"; cat "$work/stderr" >&2; return 1; fi
        [ "$current_lang" != gleam ] || break
    done
}
run_plan() {
    rp_marker=$(jq -r --arg l "$current_lang" '.languages[$l].run[0]' "$config")
    case "$rp_marker" in
        @exe)
            [ -f "$lang_dir/$current_bench" ] || { log "Missing binary: $lang_dir/$current_bench"; return 1; }
            jq -nc --arg path "$lang_dir/$current_bench" '[$path]';;
        @csharp)
            rp_binary=
            for rp_path in "$lang_dir/.bench_build/$current_bench/out/$current_bench.dll" "$lang_dir/$current_bench.dll" "$lang_dir/bin/Release/net10.0/main.dll"; do
                if [ -f "$rp_path" ]; then rp_binary=$rp_path; break; fi
            done
            [ -n "$rp_binary" ] || { log 'Missing C# assembly; compile first'; return 1; }
            rp_dotnet=$(resolve_tool dotnet) || return 1
            jq -nc --arg dotnet "$rp_dotnet" --arg path "$rp_binary" '[$dotnet,$path]';;
        *)
            [ -f "$(source_file)" ] || { log 'Missing benchmark source'; return 1; }
            jq -c --arg s "$current_suite" --arg l "$current_lang" --arg b "$current_bench" '
              .suites[$s] as $suite | (.languages[$l].run) |
              map(gsub("\\{bf\\}";$b)|gsub("\\{cls\\}";($suite.java_class[$b]//$b))|
                  gsub("\\{module\\}";(if $l=="erlang" then $suite.erlang_module[$b]//$b else $suite.gleam_module[$b]//$b end)))' "$config";;
    esac
}
for current_suite in $suites; do
    directory=$(jq -r --arg s "$current_suite" '.suites[$s].dir' "$config")
    [ -d "$script_dir/Benchmarks/$directory" ] || die "Missing suite: $current_suite"
    enabled=0
    for current_lang in $languages; do
        folder=$current_lang; [ "$folder" != xcx-no-jit ] || folder=xcx
        lang_dir=$script_dir/Benchmarks/$directory/$folder
        [ -d "$lang_dir" ] || continue
        enabled=$((enabled+1)); category=$(jq -r --arg l "$current_lang" '.languages[$l].cat' "$config")
        base=$(jq -c --arg s "$current_suite" --arg l "$current_lang" '
          .suites[$s].lang_runs[$l]//.suites[$s].runs[.languages[$l].cat]' "$config")
        runs=${runs_override:-$(printf '%s' "$base"|jq '.[0]')}
        discard=${discard_override:-$(printf '%s' "$base"|jq '.[1]')}
        timeout=${timeout_override:-$(jq -r --arg s "$current_suite" '.suites[$s].timeout' "$config")}
        log "[$current_suite/$current_lang] $runs measured, $discard discarded fresh-process runs"
        for file in cases builds tools hashes; do : >"$work/$file.ndjson"; done
        lang_open=true; language_error=; language_status=completed
        for current_bench in $(jq -r --arg s "$current_suite" '.suites[$s].bench_files[]' "$config"); do
            src=$(source_file)
            if [ -f "$src" ]; then jq -nc --arg key "$src" --arg value "$(hash_file "$src")" '{key:$key,value:$value}' >>"$work/hashes.ndjson"; fi
        done
        if [ "$current_suite" = loop ]; then
            case "$current_lang" in c|cpp) src=$script_dir/Benchmarks/loop_suite/loop_barrier.h
                jq -nc --arg key "$src" --arg value "$(hash_file "$src")" '{key:$key,value:$value}' >>"$work/hashes.ndjson";; esac
        fi
        if [ "$skip_compile" = false ] && ! build_language; then language_status=failed; fi
        if [ "$language_status" = completed ]; then
            for tool in $(needed_tools "$current_lang"); do
                if path=$(resolve_tool "$tool"); then
                    jq -c --arg name "$tool" --arg path "$path" '[$path]+(.version_args[$name]//["--version"])' "$config" >"$work/command.json"
                    run_native "$work/command.json" 10 "$script_dir"
                    jq -c --arg name "$tool" '{name:$name,result:.}' "$work/process.json" >>"$work/tools.ndjson"
                else language_status=failed;language_error="Missing required tool: $tool";break;fi
            done
        fi
        if [ "$language_status" = completed ]; then
            for current_bench in $(jq -r --arg s "$current_suite" '.suites[$s].bench_files[]' "$config"); do
                : >"$work/samples.ndjson"; case_open=true; case_status=completed; case_error=
                if ! run_plan >"$work/command.json"; then case_status=failed;case_error='Missing source or compiled artifact'
                else
                    case "$current_lang" in
                        c|cpp|csharp) :;;
                        *)
                            if [ "$newest" = true ]; then
                                case "$current_lang" in xcx*)
                                    path=${XCX_NEWEST_EXE:-$script_dir/../xcx5.0a_workspace/target/release/xcx}
                                    jq --arg path "$path" '.[0]=$path' "$work/command.json" >"$work/resolved.json";mv "$work/resolved.json" "$work/command.json";;
                                esac
                            fi
                            if ! resolve_command "$work/command.json"; then case_status=failed;case_error='Missing runtime'; fi;;
                    esac
                fi
                if [ "$case_status" = completed ]; then
                    index=0
                    while [ "$index" -lt "$((runs+discard))" ]; do
                        run_native "$work/command.json" "$timeout" "$lang_dir"
                        index=$((index+1)); discarded=false; [ "$index" -gt "$discard" ] || discarded=true
                        if [ "$rn_exit" -eq 0 ]; then
                            ctx=$(jq -nc --arg suite "$current_suite" --arg language "$current_lang" --arg bench "$current_bench" '{suite:$suite,language:$language,bench:$bench}')
                            if format parse "$ctx" "$work/empty" "$work/stdout" >"$work/metrics.json"; then
                                jq -c --argjson index "$index" --argjson discarded "$discarded" --slurpfile metrics "$work/metrics.json" \
                                  '.+{index:$index,discarded:$discarded,status:"completed",metrics:$metrics[0]}' "$work/process.json" >>"$work/samples.ndjson"
                            else case_status=failed;case_error='Missing or invalid timing fields'; fi
                        else case_status=failed;case_error="Process failed (exit $rn_exit): $rn_error"; fi
                        case " $verbose_languages " in *" $current_lang "*) cat "$work/stdout" >&2;cat "$work/stderr" >&2;; esac
                        if [ "$case_status" != completed ]; then
                            jq -c --argjson index "$index" --argjson discarded "$discarded" --arg error "$case_error" \
                              '.+{index:$index,discarded:$discarded,status:"failed",error:$error}' "$work/process.json" >>"$work/samples.ndjson"
                            break
                        fi
                    done
                fi
                finalize_case "$case_status" "$case_error"
                if [ "$case_status" != completed ]; then language_status=failed;language_error="$current_bench: $case_error";log "[FAIL] $current_lang/$current_bench : $case_error";fi
            done
        fi
        finalize_lang "$language_status" "$language_error"
        if [ "$language_status" != completed ]; then failed=1;log "[FAIL] $current_lang : $language_error";fi
        write_report
    done
    [ "$enabled" -gt 0 ] || die "No matching source directories for $current_suite"
done
format markdown '{}' "$work/report.json" "$work/empty"
exit "$failed"
