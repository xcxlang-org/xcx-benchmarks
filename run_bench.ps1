#requires -Version 5.1
# Standalone Windows PowerShell runner; benchmark-config.json is the shared policy.
$ErrorActionPreference='Stop'
Set-StrictMode -Version 2
$script:Root=$PSScriptRoot
$script:InputArguments=@($args)
$script:Config=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'benchmark-config.json') -Raw | ConvertFrom-Json
$script:Tools=@{}; $script:ExitCode=0; $script:Report=$null; $script:ReportPath=$null; $script:Active=$null
$script:Utf8=New-Object System.Text.UTF8Encoding($false)
. (Join-Path $PSScriptRoot 'runner-windows.ps1')

function Usage {
    @'
XCX benchmarks - standalone PowerShell runner (Windows, PowerShell 5.1+)
  .\run_bench.ps1 list | check | main | loop | func_arith | all
  .\run_bench.ps1 main --languages xcx node c cpp --runs 30 --discard 0
Options: --languages LANG... --verbose LANG... --only-jit --only-aot
  --only-interpreted --runs N --discard N (--warmup: alias) --skip-compile
  --timeout SECONDS --compile-timeout SECONDS --output FILE --dry-run
  --newest --xcx-no-jit --version --help
Defaults and toolchains: benchmark-config.json. No Python engine required.
'@
}
function Main {
    $script:Options=@{languages=@();verbose=@();categories=@();runs=$null;discard=$null;timeout=$null;
        compile_timeout=300.0;output=$null;dry_run=$false;skip_compile=$false;newest=$false;no_jit=$false}
    $requested=@()
    for ($i=0;$i -lt $script:InputArguments.Count;$i++) {
        $arg=[string]$script:InputArguments[$i]
        switch ($arg) {
            {$_ -in @('--help','-h')} {Usage;return}
            '--version' {Write-Output $script:Config.bench_version;return}
            {$_ -in @('--languages','--only-lang','--verbose')} {
                $key=if ($arg -eq '--verbose') {'verbose'} else {'languages'}
                $start=$i
                while ($i+1 -lt $script:InputArguments.Count -and $script:InputArguments[$i+1] -notlike '-*') {
                    $i++;$script:Options[$key] += Canonical-Language $script:InputArguments[$i]
                }
                if ($i -eq $start) {throw "$arg requires at least one language"}
                break
            }
            {$_ -in @('--runs','--discard','--warmup','--timeout','--compile-timeout','--output','-o')} {
                if ($i+1 -ge $script:InputArguments.Count) {throw "Missing value after $arg"}
                $i++;$value=[string]$script:InputArguments[$i]
                $key=$arg.TrimStart('-').Replace('-','_')
                if ($key -eq 'warmup') {$key='discard'};if ($key -eq 'o') {$key='output'}
                if ($key -eq 'output') {$script:Options.output=$value;break}
                if ($key -in @('runs','discard')) {
                    $number=0
                    if (-not [int]::TryParse($value,[ref]$number) -or $number -lt $(if ($key -eq 'runs') {1} else {0})) {throw "Invalid $arg value: $value"}
                } else {
                    $number=[double]::Parse($value,[Globalization.CultureInfo]::InvariantCulture)
                    if ([double]::IsNaN($number) -or [double]::IsInfinity($number) -or $number -le 0) {throw "Invalid timeout: $value"}
                }
                $script:Options[$key]=$number;break
            }
            '--only-jit' {$script:Options.categories += 'jit';break}
            '--only-aot' {$script:Options.categories += 'aot';break}
            '--only-interpreted' {$script:Options.categories += 'int';break}
            '--dry-run' {$script:Options.dry_run=$true;break}
            {$_ -in @('--skip-compile','--no-compile')} {$script:Options.skip_compile=$true;break}
            {$_ -in @('--newest','--newst')} {$script:Options.newest=$true;break}
            '--xcx-no-jit' {$script:Options.no_jit=$true;break}
            '--force' {Log '--force cannot bypass an active OS lock.';break}
            '--' {break}
            default {if ($arg -like '-*') {throw "Unknown option: $arg"};$requested += $arg}
        }
    }
    if (-not $requested.Count) {Usage;return}
    foreach ($name in $requested) {
        if ($name -notin @('all','list','check') -and $name -notin @(Keys $script:Config.suites)) {throw "Unknown suite: $name"}
    }
    if (-not $script:Options.categories.Count) {$script:Options.categories=@('int','jit','aot')}
    if ($script:Options.no_jit -and $script:Options.languages -contains 'xcx') {$script:Options.languages += 'xcx-no-jit'}
    $languages=@(Keys $script:Config.languages | Where-Object {
        $info=Field $script:Config.languages $_
        $info.cat -in $script:Options.categories -and
        (-not $script:Options.languages.Count -or $_ -in $script:Options.languages) -and
        (-not (Field $info 'optional' $false) -or $script:Options.no_jit -or $_ -in $script:Options.languages)
    })
    if ($requested -contains 'list') {
        foreach ($name in $script:Config.suite_order) {Write-Output "$name : Benchmarks/$((Field $script:Config.suites $name).dir)"}
        Write-Output ('Languages: '+((Keys $script:Config.languages) -join ', '))
    }
    if ($requested -contains 'check') {
        foreach ($lang in $languages) {
            try {
                $info=Field $script:Config.languages $lang;$tools=@()
                if ($info.run[0] -notin @('@exe','@csharp')) {$tools += Runtime-Tool $lang $info}
                if ($lang -eq 'csharp') {$tools += 'dotnet'}
                $compiler=Field $script:Config.compilers $lang
                if (-not $script:Options.skip_compile -and $compiler) {$tools += $compiler[0]}
                foreach ($tool in @($tools | Select-Object -Unique)) {[void](Resolve-Tool $tool)}
                Write-Output "[ OK ] $lang"
            } catch {Write-Output "[MISS] $lang : $($_.Exception.Message)";$script:ExitCode=1}
        }
        if ($script:ExitCode) {return}
    }
    $suites=@($requested | Where-Object {$_ -notin @('list','check')} | Select-Object -Unique)
    if ($suites -contains 'all') {
        if ($suites.Count -ne 1) {throw 'Do not combine all with named suites'}
        $suites=@($script:Config.suite_order | Where-Object {
            Test-Path -LiteralPath (Join-Path $script:Root ('Benchmarks/'+(Field $script:Config.suites $_).dir)) -PathType Container
        })
    }
    if (-not $suites.Count) {return}
    if ($env:OS -ne 'Windows_NT') {throw 'Use run_bench.sh on POSIX systems.'}
    $lock=$null
    try {
        if (-not $script:Options.dry_run) {
            $lock=[IO.File]::Open((Join-Path $script:Root '.bench_lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::ReadWrite)
            try {$lock.Lock(0,1)} catch {throw 'Another benchmark runner holds the OS lock.'}
            $destination=if ($script:Options.output) {$script:Options.output} else {
                Join-Path $script:Root ('results/'+[DateTime]::UtcNow.ToString('yyyyMMddTHHmmss.fffffffZ')+"_$PID.json")
            }
            $script:ReportPath=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($destination)
            [void][IO.Directory]::CreateDirectory((Split-Path $script:ReportPath))
            $reservation=[IO.File]::Open($script:ReportPath,[IO.FileMode]::CreateNew);$reservation.Dispose()
            $script:Report=[ordered]@{schema_version=1;runner='powershell';bench_version=$script:Config.bench_version;
                started_at=(Now);finished_at=$null;status='running';arguments=@($script:InputArguments);
                config_sha256=(Get-FileHash -LiteralPath (Join-Path $script:Root 'benchmark-config.json') -Algorithm SHA256).Hash;
                environment=@{os=[Environment]::OSVersion.VersionString;architecture=$env:PROCESSOR_ARCHITECTURE;
                    processor=$env:PROCESSOR_IDENTIFIER;logical_cpus=[Environment]::ProcessorCount;
                    powershell=$PSVersionTable.PSVersion.ToString();process_policy='sequential fresh process per sample'};
                suites=(New-List);errors=(New-List)}
            Save-Report
        }
        foreach ($suiteName in $suites) {
            $cfg=Field $script:Config.suites $suiteName
            $enabled=@($languages | Where-Object {Test-Path -LiteralPath (Lang-Directory $cfg $_) -PathType Container})
            if (-not $enabled.Count) {throw "No matching source directories for suite $suiteName"}
            $suite=[ordered]@{name=$suiteName;status='running';languages=(New-List)}
            if (-not $script:Options.dry_run) {$script:Report.suites.Add($suite)}
            foreach ($lang in $enabled) {
                $info=Field $script:Config.languages $lang
                $base=Field $cfg.lang_runs $lang (Field $cfg.runs $info.cat)
                $runs=if ($null -ne $script:Options.runs) {$script:Options.runs} else {$base[0]}
                $discard=if ($null -ne $script:Options.discard) {$script:Options.discard} else {$base[1]}
                $timeout=if ($null -ne $script:Options.timeout) {$script:Options.timeout} else {$cfg.timeout}
                Log "[$suiteName/$lang] $runs measured, $discard discarded fresh-process runs"
                $entry=[ordered]@{language=$lang;category=$info.cat;status='running';measured_runs=$runs;discarded_runs=$discard;
                    compilation=(New-List);benchmarks=(New-List);metrics=@{};toolchains=@{};source_sha256=@{}}
                $suite.languages.Add($entry)
                if ($script:Options.dry_run) {
                    foreach ($bf in $cfg.bench_files) {
                        Log ('[source] '+(Source-File $cfg $lang $bf))
                        if (-not $script:Options.skip_compile -and ($lang -in @('csharp','gleam') -or (Field $script:Config.compilers $lang))) {
                            Log ('[build] '+((Build-Command $cfg $lang $bf) -join ' '))
                        }
                    }
                    continue
                }
                try {
                    foreach ($bf in $cfg.bench_files) {
                        $src=Source-File $cfg $lang $bf
                        if (Test-Path -LiteralPath $src -PathType Leaf) {$entry.source_sha256[$src]=(Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash}
                    }
                    if ($cfg.kind -eq 'loop' -and $lang -in @('c','cpp')) {
                        $header=Join-Path $script:Root 'Benchmarks/loop_suite/loop_barrier.h'
                        $entry.source_sha256[$header]=(Get-FileHash -LiteralPath $header -Algorithm SHA256).Hash
                    }
                    if (-not $script:Options.skip_compile) {Build-Language $cfg $lang $entry}
                    $tools=@()
                    if ($info.run[0] -notin @('@exe','@csharp')) {$tools += Runtime-Tool $lang $info}
                    if ($lang -eq 'csharp') {$tools += 'dotnet'}
                    $compiler=Field $script:Config.compilers $lang
                    if ($compiler) {$tools += $compiler[0]}
                    foreach ($tool in @($tools | Select-Object -Unique)) {
                        try {
                            $path=Resolve-Tool $tool;$version=@(Field $script:Config.version_args $tool @('--version'))
                            $entry.toolchains[$tool]=Run-Process (@($path)+$version) $script:Root 10
                        } catch {$entry.toolchains[$tool]=@{error=$_.Exception.Message}}
                    }
                    foreach ($bf in $cfg.bench_files) {
                        $keys=@(Metric-Keys $cfg $bf);$values=@{}
                        foreach ($key in $keys) {$values[$key]=New-List}
                        $case=[ordered]@{name=$bf;status='running';samples=(New-List);statistics=@{}}
                        $entry.benchmarks.Add($case)
                        try {
                            $command=@(Run-Command $cfg $lang $bf)
                            $dllDirectory=''
                            if ($lang -in @('c','cpp')) {
                                try {$dllDirectory=Split-Path (Resolve-Tool $(if ($lang -eq 'c') {'gcc'} else {'g++'}))} catch {}
                            }
                            for ($n=0;$n -lt $runs+$discard;$n++) {
                                $sample=Run-Process $command (Lang-Directory $cfg $lang) $timeout $dllDirectory
                                $sample.index=$n+1;$sample.discarded=$n -lt $discard;$sample.status='running';$case.samples.Add($sample)
                                if ($lang -in $script:Options.verbose) {Log $sample.stdout;Log $sample.stderr}
                                if ($sample.error -or $sample.returncode -ne 0) {
                                    $sample.status='failed';throw "Process failed: $($sample.error) exit=$($sample.returncode)"
                                }
                                try {$sample.metrics=Parse-Metrics $cfg $lang $bf $sample.stdout}
                                catch {$sample.status='failed';$sample.error=$_.Exception.Message;throw}
                                $sample.status='completed'
                                if (-not $sample.discarded) {foreach ($key in $keys) {$values[$key].Add($sample.metrics[$key])}}
                            }
                            $case.status='completed'
                        } catch {$case.status='failed';$case.error=$_.Exception.Message;$entry.status='failed';$script:ExitCode=1;Log "[FAIL] $lang/$bf : $($case.error)"}
                        foreach ($key in $keys) {
                            $stats=Statistics $values[$key];$case.statistics[$key]=$stats
                            $entry.metrics[$key]=if ($case.status -eq 'completed' -and $values[$key].Count -eq $runs) {
                                if ($stats.ContainsKey('mean_ms')) {$stats.mean_ms} else {'N/A'}
                            } else {$null}
                            if ((Field $stats 'cv' 0) -gt 0.10) {Log "[WARN] $lang/$key : sample standard deviation exceeds 10% of mean"}
                            if ($stats.ContainsKey('mean_ms') -and $stats.mean_ms -eq 0) {Log "[WARN] $lang/$key : timer resolution insufficient (zero-only samples)"}
                        }
                    }
                    if ($entry.status -eq 'running') {$entry.status='completed'}
                } catch {$entry.status='failed';$entry.error=$_.Exception.Message;$script:ExitCode=1;Log "[FAIL] $lang : $($entry.error)"}
                Save-Report
            }
            if (-not $script:Options.dry_run) {
                $suite.status=if (@($suite.languages | Where-Object {$_.status -eq 'failed'}).Count) {'failed'} else {'completed'}
                Render-Suite $cfg $suite;Save-Report
            }
        }
        if ($null -ne $script:Report) {$script:Report.status=if ($script:ExitCode) {'failed'} else {'completed'}}
    } catch {
        if ($null -ne $script:Report) {
            $script:Report.status='failed'
            $script:Report.errors.Add($_.Exception.Message)
        }
        if ($script:ExitCode -eq 0) {$script:ExitCode=2}
        throw
    } finally {
        if ($null -ne $script:Active) {$script:Active.Dispose();$script:Active=$null}
        if ($null -ne $script:Report) {
            if ($script:Report.status -eq 'running') {$script:Report.status='interrupted';$script:ExitCode=130}
            $script:Report.finished_at=Now;Save-Report;Log "JSON report: $script:ReportPath"
        }
        if ($null -ne $lock) {$lock.Dispose()}
    }
}
try {Main} catch {Log "Runner error: $($_.Exception.Message)";if ($script:ExitCode -ne 130) {$script:ExitCode=2}}
exit $script:ExitCode
