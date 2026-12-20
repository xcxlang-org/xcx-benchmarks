#requires -Version 5.1
# No Pester, Python, or third-party PowerShell modules required.
$ErrorActionPreference='Stop'
Set-StrictMode -Version 2
$script:Root=Split-Path $PSScriptRoot
$script:Config=Get-Content -LiteralPath (Join-Path $script:Root 'benchmark-config.json') -Raw | ConvertFrom-Json
$script:Utf8=New-Object Text.UTF8Encoding($false)
$script:Tools=@{};$script:Active=$null
. (Join-Path $script:Root 'runner-windows.ps1')
$fixtures=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'runner-conformance.json') -Raw | ConvertFrom-Json
$script:Checks=0
function Assert($Condition,[string]$Message) {
    if (-not $Condition) {throw "FAIL: $Message"}
    $script:Checks++
}
function Near($A,$B) {
    if ($null -eq $A -or $null -eq $B) {return $null -eq $A -and $null -eq $B}
    return [Math]::Abs([double]$A-[double]$B) -le 0.000000001*[Math]::Max(1,[Math]::Abs([double]$B))
}
$tempRoot=[IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$scratch=Join-Path $tempRoot ('xcx-native-test-'+[Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($scratch)
$hostExe=Join-Path $PSHOME 'pwsh.exe'
if (-not [IO.File]::Exists($hostExe)) {$hostExe=Join-Path $PSHOME 'powershell.exe'}
$jq=Get-Command jq -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
function Jq-Mode([string]$Mode,$Context,[string]$Payload,[string]$Text) {
    $command=@($jq.Source,'-n','--arg','mode',$Mode,'--argjson','context',($Context | ConvertTo-Json -Compress -Depth 100),
        '--slurpfile','config',(Join-Path $script:Root 'benchmark-config.json'),'--slurpfile','payload',$Payload,
        '--rawfile','text',$Text,'-f',(Join-Path $script:Root 'runner-format.jq'))
    return Run-Process $command $script:Root 10
}
try {
    $empty=Join-Path $scratch 'empty';[IO.File]::WriteAllText($empty,'',$script:Utf8)
    foreach ($suiteName in @('main','loop','func_arith')) {
        $cfg=Field $script:Config.suites $suiteName
        foreach ($bench in $cfg.bench_files) {
            $source=Source-File $cfg 'gleam' $bench
            Assert (Test-Path -LiteralPath $source -PathType Leaf) ("Gleam source resolves: $suiteName/$bench")
        }
    }
    # Portable discovery fixtures: arbitrary paths, no dependence on an installed Python.
    $customLocal=Join-Path $scratch 'app data [fixture]'
    $modern=Join-Path $customLocal 'Python/pythoncore-9.8-64/python.exe'
    $traditional=Join-Path $customLocal 'Programs/Python/Python398/python.exe'
    foreach ($path in @($modern,$traditional)) {
        [void][IO.Directory]::CreateDirectory((Split-Path $path))
        [IO.File]::WriteAllBytes($path,[byte[]]@(0))
    }
    $originalLocal=$env:LOCALAPPDATA
    try {
        $env:LOCALAPPDATA=$customLocal
        $found=@(Get-CpythonInstallations)
        Assert ($modern -in $found) 'install-manager layout works under another profile path'
        Assert ($traditional -in $found) 'traditional installer layout and bracketed paths are discovered'
    } finally {$env:LOCALAPPDATA=$originalLocal}
    $listing=@'
 -V:3.98 * D:\Arbitrary Folder\python.exe
 -V:3.97   "E:\Another Folder\python.exe"
 -V:3.96   \\server\shared folder\python.exe
'@
    $listed=@(Read-PythonLauncherPaths $listing)
    Assert ($listed.Count -eq 3) 'launcher listings accept different drives and UNC paths'
    Assert ($listed[1] -eq 'E:\Another Folder\python.exe') 'quoted launcher path parsed without quotes'
    $fixtureBin=Join-Path $scratch 'fixture tools'
    $customPython=Join-Path $scratch 'custom distribution/python.exe'
    $pathPython=Join-Path $fixtureBin 'python.exe'
    $pathPyPy=Join-Path $fixtureBin 'python3.exe'
    $brokenPython=Join-Path $fixtureBin 'broken.exe'
    $python2=Join-Path $fixtureBin 'python2.exe'
    $storePython=Join-Path $scratch 'Microsoft/WindowsApps/python.exe'
    foreach ($path in @($customPython,$pathPython,$pathPyPy,$brokenPython,$python2,$storePython)) {
        [void][IO.Directory]::CreateDirectory((Split-Path $path))
        [IO.File]::WriteAllBytes($path,[byte[]]@(0))
    }
    $savedFunctions=@{}
    foreach ($name in @('Run-Process','Get-CpythonInstallations','Get-CpythonLauncherCandidates')) {
        $savedFunctions[$name]=(Get-Item -LiteralPath ('Function:\'+$name)).ScriptBlock
    }
    $savedPath=$env:PATH;$savedOverride=$env:PYTHON_EXE
    $savedAliases=@($script:Config.tool_aliases.python)
    $script:FixtureIdentity=@{}
    $script:FixtureIdentity[$pathPython]=@('CPython',3)
    $script:FixtureIdentity[$pathPyPy]=@('PyPy',3)
    $script:FixtureIdentity[$customPython]=@('CPython',3)
    $script:FixtureIdentity[$python2]=@('CPython',2)
    $script:FixtureIdentity[$storePython]=@('CPython',3)
    try {
        Set-Item -LiteralPath 'Function:\Run-Process' -Value {
            param([string[]]$Command,[string]$WorkingDirectory,[double]$Timeout,[string]$CompilerDirectory='', [hashtable]$EnvironmentOverrides=@{})
            $script:FixtureProbes++
            $script:FixtureProbedPaths += $Command[0]
            if ($EnvironmentOverrides['PYTHON_MANAGER_AUTOMATIC_INSTALL'] -ne 'false') {$script:FixtureNoInstall=$false}
            $identity=$script:FixtureIdentity[$Command[0]]
            if ($null -eq $identity) {return @{returncode=9;stdout='';stderr='unusable executable';error=$null}}
            return @{returncode=0;stdout=($identity -join [Environment]::NewLine);stderr='';error=$null}
        }
        Set-Item -LiteralPath 'Function:\Get-CpythonInstallations' -Value {
            $script:FixtureInstallReads++;$script:FixtureInstalls
        }
        Set-Item -LiteralPath 'Function:\Get-CpythonLauncherCandidates' -Value {
            $script:FixtureLauncherReads++;$script:FixtureLauncherPaths
        }
        $scenarios=@(
            @{name='PATH with PyPy shadowing python3';aliases=@('python3','python');installs=@();launcher=@();expected=$pathPython},
            @{name='single PyPy alias and off-PATH registry/install path';aliases=@('python3');installs=@($customPython);launcher=@();expected=$customPython},
            @{name='launcher-only installation in arbitrary directory';aliases=@('python3');installs=@();launcher=@($customPython);expected=$customPython},
            @{name='broken executable before working CPython';aliases=@('broken','python');installs=@();launcher=@();expected=$pathPython},
            @{name='Python 2 rejected before Python 3';aliases=@('python2','python');installs=@();launcher=@();expected=$pathPython},
            @{name='missing CPython is reported';aliases=@('python3');installs=@();launcher=@();expected=$null},
            @{name='explicit custom executable';aliases=@('python3');installs=@();launcher=@();override=$customPython;expected=$customPython},
            @{name='incompatible explicit override is respected';aliases=@('python');installs=@($customPython);launcher=@();override=$pathPyPy;expected=$null}
            @{name='working Store alias without other registrations';aliases=@($storePython);installs=@();launcher=@();expected=$storePython},
            @{name='direct installation preferred over Store alias';aliases=@($storePython);installs=@($customPython);launcher=@();expected=$customPython;unprobed=$storePython}
        )
        $env:PATH=$fixtureBin
        foreach ($scenario in $scenarios) {
            $env:PYTHON_EXE=Field $scenario 'override'
            $script:Config.tool_aliases.python=$scenario.aliases
            $script:FixtureInstalls=$scenario.installs;$script:FixtureLauncherPaths=$scenario.launcher
            $script:FixtureProbes=0;$script:FixtureInstallReads=0;$script:FixtureLauncherReads=0
            $script:FixtureProbedPaths=@();$script:FixtureNoInstall=$true
            [void]$script:Tools.Remove('python')
            $actual=$null;$errorSeen=$false
            try {$actual=Resolve-Tool python} catch {$errorSeen=$true}
            Assert ($actual -eq $scenario.expected) $scenario.name
            Assert ($errorSeen -eq ($null -eq $scenario.expected)) ($scenario.name+' error status')
            Assert $script:FixtureNoInstall 'interpreter probes disable automatic installation'
            if (Field $scenario 'unprobed') {Assert ($scenario.unprobed -notin $script:FixtureProbedPaths) 'Store alias skipped when a direct executable works'}
            if ($null -ne $actual) {
                $probes=$script:FixtureProbes
                Assert ((Resolve-Tool python) -eq $actual -and $script:FixtureProbes -eq $probes) 'resolved executable is cached'
            }
            if (Field $scenario 'override') {
                Assert ($script:FixtureInstallReads -eq 0 -and $script:FixtureLauncherReads -eq 0) 'explicit override never falls back to another installation'
            }
        }
    } finally {
        foreach ($name in $savedFunctions.Keys) {Set-Item -LiteralPath ('Function:\'+$name) -Value $savedFunctions[$name]}
        $env:PATH=$savedPath;$env:PYTHON_EXE=$savedOverride
        $script:Config.tool_aliases.python=$savedAliases
        [void]$script:Tools.Remove('python')
    }
    $pypy=Get-Command pypy3 -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $installations=@(Get-CpythonInstallations | Where-Object {Test-Path -LiteralPath $_ -PathType Leaf})
    if ($null -ne $pypy -and $installations.Count -gt 0) {
        $originalAliases=@($script:Config.tool_aliases.python)
        $originalOverride=[Environment]::GetEnvironmentVariable('PYTHON_EXE')
        try {
            # Reproduce PyPy shadowing python/python3 while CPython is off PATH.
            $env:PYTHON_EXE=$null
            $script:Config.tool_aliases.python=@($pypy.Source)
            [void]$script:Tools.Remove('python')
            $resolvedPython=Resolve-Tool 'python'
            Assert ($resolvedPython -ne $pypy.Source) 'CPython discovery rejects a PyPy alias'
            Assert ($resolvedPython -in $installations) 'CPython installation discovered outside PATH'
            $identity=Run-Process @($resolvedPython,'-c','import platform; print(platform.python_implementation())') $script:Root 5
            Assert ($identity.returncode -eq 0 -and $identity.stdout.Trim() -eq 'CPython') 'discovered executable is CPython'
            $env:PYTHON_EXE=$pypy.Source
            [void]$script:Tools.Remove('python')
            $rejected=$false
            try {[void](Resolve-Tool 'python')} catch {$rejected=$true}
            Assert $rejected 'explicit incompatible interpreter is not silently replaced'
        } finally {
            $env:PYTHON_EXE=$originalOverride
            $script:Config.tool_aliases.python=$originalAliases
            [void]$script:Tools.Remove('python')
        }
    }
    foreach ($fixture in $fixtures.parsing) {
        $cfg=Field $script:Config.suites $fixture.suite;$actual=$null;$errorSeen=$false
        try {$actual=Parse-Metrics $cfg $fixture.language $fixture.bench $fixture.stdout} catch {$errorSeen=$true}
        $invalid=Field $fixture 'invalid' $false
        Assert ($errorSeen -eq $invalid) ('PowerShell parser: '+$fixture.suite+'/'+$fixture.bench)
        if (-not $invalid) {
            foreach ($key in (Keys $fixture.expected)) {
                $expected=Field $fixture.expected $key
                Assert $(if ($expected -is [string]) {$actual[$key] -eq $expected} else {Near $actual[$key] $expected}) ('parsed '+$key)
            }
        }
        if ($null -ne $jq) {
            $text=Join-Path $scratch 'stdout.txt';[IO.File]::WriteAllText($text,$fixture.stdout,$script:Utf8)
            $result=Jq-Mode parse @{suite=$fixture.suite;language=$fixture.language;bench=$fixture.bench} $empty $text
            Assert (($result.returncode -ne 0) -eq $invalid) ('SH jq parser: '+$fixture.suite+'/'+$fixture.bench+' '+$result.stderr)
            if (-not $invalid) {
                $jqMetrics=$result.stdout | ConvertFrom-Json
                foreach ($key in (Keys $fixture.expected)) {
                    $value=Field $jqMetrics $key;$expected=Field $fixture.expected $key
                    Assert $(if ($expected -is [string]) {$value -eq $expected} else {Near $value $expected}) ('SH jq value '+$key)
                }
            }
        }
    }
    foreach ($fixture in $fixtures.statistics) {
        $stats=Statistics $fixture.values
        Assert (Near $stats.mean_ms $fixture.mean) 'PowerShell mean'
        Assert (Near $stats.median_ms $fixture.median) 'PowerShell median'
        Assert (Near $stats.stdev_ms $fixture.stdev) 'PowerShell sample standard deviation'
        if ($null -ne $jq) {
            $result=Jq-Mode stats @{values=$fixture.values} $empty $empty
            Assert ($result.returncode -eq 0) ('jq statistics: '+$result.stderr)
            $js=$result.stdout | ConvertFrom-Json
            Assert (Near $js.mean_ms $stats.mean_ms) 'same mean in both native runners'
            Assert (Near $js.median_ms $stats.median_ms) 'same median in both native runners'
            Assert (Near $js.stdev_ms $stats.stdev_ms) 'same sample deviation in both native runners'
        }
    }
    if ($null -ne $jq) {
        $argumentProbe=Run-Process @($jq.Source,'-nc','--args','$ARGS.positional','--','--languages','node','--output','path with spaces') $script:Root 10
        Assert ($argumentProbe.returncode -eq 0) ('SH argument JSON: '+$argumentProbe.stderr)
        $passed=$argumentProbe.stdout | ConvertFrom-Json
        Assert ($passed[0] -eq '--languages' -and $passed[3] -eq 'path with spaces') 'SH preserves flags and paths in argument metadata'
        $samples=Join-Path $scratch 'samples.ndjson'
        $records=@()
        foreach ($v in @(1000,10,20)) {
            $records += (@{status='completed';discarded=($v -eq 1000);metrics=@{cross_func=$v;inline_arith=$v;array_alloc=$v}} | ConvertTo-Json -Compress)
        }
        [IO.File]::WriteAllText($samples,($records -join [char]10),$script:Utf8)
        $result=Jq-Mode case @{suite='func_arith';name='main';status='completed';runs=2} $samples $empty
        Assert ($result.returncode -eq 0) ('SH case aggregation: '+$result.stderr)
        $caseData=$result.stdout | ConvertFrom-Json
        Assert ($caseData.metrics.cross_func -eq 15 -and $caseData.statistics.cross_func.count -eq 2) 'SH excludes discarded samples'
        $result=Jq-Mode case @{suite='func_arith';name='main';status='failed';runs=3} $samples $empty
        $caseData=$result.stdout | ConvertFrom-Json
        Assert ($null -eq $caseData.metrics.cross_func) 'SH refuses partial failed-batch average'
        $entries=Join-Path $scratch 'entries.ndjson'
        $node=@{suite='main';language='node';category='jit';status='completed';metrics=@{fib=1;lcg=8;sieve=27;json=3}}
        $nativeC=@{suite='main';language='c';category='aot';status='completed';metrics=@{fib=2;lcg=16;sieve=54;json='N/A'}}
        [IO.File]::WriteAllText($entries,(@(($node | ConvertTo-Json -Compress),($nativeC | ConvertTo-Json -Compress)) -join [char]10),$script:Utf8)
        $result=Jq-Mode report @{suite_names=@('main');bench_version='0.6.0'} $entries $empty
        Assert ($result.returncode -eq 0) ('SH report aggregation: '+$result.stderr)
        $jqReport=$result.stdout | ConvertFrom-Json
        $cResult=$jqReport.suites[0].languages | Where-Object language -eq c
        Assert (Near $cResult.reported_metrics.json 9) 'SH proportional JSON penalty'
        Assert ($cResult.metrics.json -eq 'N/A') 'SH preserves raw unmeasured JSON marker'
        $suite=@{name='main';languages=@($node,$nativeC)}
        [void]@(Render-Suite $script:Config.suites.main $suite)
        Assert (Near $nativeC.reported_metrics.json 9) 'same JSON penalty in PowerShell'
        $suite.languages=@($nativeC)
        [void]@(Render-Suite $script:Config.suites.main $suite)
        Assert ($null -eq $nativeC.reported_metrics.json) 'no fabricated penalty without baseline'
    }
    # Real CLI with a controlled native PowerShell benchmark fixture.
    $clone=Join-Path $scratch 'repository with spaces'
    [void][IO.Directory]::CreateDirectory($clone)
    foreach ($file in @('run_bench.ps1','run_bench.sh','runner-windows.ps1','runner-process.cs','runner-format.jq','benchmark-config.json')) {
        Copy-Item -LiteralPath (Join-Path $script:Root $file) -Destination (Join-Path $clone $file)
    }
    $fixtureConfig=Get-Content -LiteralPath (Join-Path $clone 'benchmark-config.json') -Raw | ConvertFrom-Json
    $fixtureConfig.languages.node.ext='ps1'
    $fixtureConfig.languages.node.run=@($hostExe,'-NoProfile','-NonInteractive','-File','{bf}.ps1')
    $fixtureConfig.compilers.c=@($hostExe,'-NoProfile','-NonInteractive','-Command','exit 9')
    [IO.File]::WriteAllText((Join-Path $clone 'benchmark-config.json'),($fixtureConfig | ConvertTo-Json -Depth 100),$script:Utf8)
    $lang=Join-Path $clone 'Benchmarks/func_arith/node';[void][IO.Directory]::CreateDirectory($lang)
    $program=Join-Path $lang 'main.ps1'
    $fixtureScript=@'
$n=1
if (Test-Path -LiteralPath 'state.txt') {$n=1+[int](Get-Content -LiteralPath 'state.txt' -Raw)}
[IO.File]::WriteAllText((Join-Path (Get-Location) 'state.txt'),[string]$n)
if ((Test-Path -LiteralPath 'fail.txt') -and $n -eq 2) {exit 7}
if (Test-Path -LiteralPath 'sleep.txt') {Start-Sleep -Seconds 30}
$m=@(1000,10,20)[$n-1]
Write-Output "cross_func 1M: $m ms"
if (Test-Path -LiteralPath 'bad.txt') {exit 0}
Write-Output "inline_arith 1M: $m ms"
Write-Output "array_alloc_1m: $m ms"
'@
    [IO.File]::WriteAllText($program,$fixtureScript,$script:Utf8)
    function Invoke-Runner([string[]]$Arguments) {
        return Run-Process (@($hostExe,'-NoProfile','-NonInteractive','-File',(Join-Path $clone 'run_bench.ps1'))+$Arguments) $scratch 30
    }
    $reportPath=Join-Path $clone 'successful report.json'
    $result=Invoke-Runner @('func_arith','--languages','node','--runs','2','--discard','1','--output',$reportPath)
    Assert ($result.returncode -eq 0) ('successful native CLI: '+$result.stderr)
    $report=Get-Content -LiteralPath $reportPath -Raw | ConvertFrom-Json
    $entry=$report.suites[0].languages[0]
    Assert ($report.status -eq 'completed') 'JSON completed status'
    Assert ($entry.metrics.cross_func -eq 15) 'discarded sample excluded from mean'
    Assert ($entry.benchmarks[0].samples.Count -eq 3) 'all samples retained'
    Assert ($entry.benchmarks[0].samples[0].discarded) 'discard label retained'
    Assert ($entry.benchmarks[0].statistics.cross_func.count -eq 2) 'measured sample count'
    Assert ($result.stdout -match '\| Rank \|') 'Markdown on stdout'
    foreach ($mode in @('fail','bad','sleep')) {
        Remove-Item -LiteralPath (Join-Path $lang 'state.txt') -Force
        [IO.File]::WriteAllText((Join-Path $lang "$mode.txt"),'1',$script:Utf8)
        $destination=Join-Path $clone "$mode.json"
        $arguments=@('func_arith','--languages','node','--runs','3','--discard','0','--output',$destination)
        if ($mode -eq 'sleep') {$arguments += @('--timeout','0.3')}
        $result=Invoke-Runner $arguments
        Assert ($result.returncode -eq 1) ("$mode sample fails overall command: "+$result.stderr)
        $bad=Get-Content -LiteralPath $destination -Raw | ConvertFrom-Json
        Assert ($bad.status -eq 'failed') "$mode status recorded"
        Assert ($null -eq $bad.suites[0].languages[0].metrics.cross_func) "$mode cannot produce partial average"
        Remove-Item -LiteralPath (Join-Path $lang "$mode.txt") -Force
    }
    $c=Join-Path $clone 'Benchmarks/func_arith/c';[void][IO.Directory]::CreateDirectory($c)
    [IO.File]::WriteAllText((Join-Path $c 'main.c'),'int main(void) {return 0;}',$script:Utf8)
    [IO.File]::WriteAllText((Join-Path $c 'main.exe'),'stale artifact',$script:Utf8)
    $destination=Join-Path $clone 'build-failed.json'
    $result=Invoke-Runner @('func_arith','--languages','c','--runs','1','--discard','0','--output',$destination)
    Assert ($result.returncode -eq 1) 'failed compiler fails command'
    $bad=Get-Content -LiteralPath $destination -Raw | ConvertFrom-Json
    Assert ($bad.suites[0].languages[0].benchmarks.Count -eq 0) 'stale binary never executed'
    $lock=[IO.File]::Open((Join-Path $clone '.bench_lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::ReadWrite)
    try {
        $lock.Lock(0,1)
        $result=Invoke-Runner @('func_arith','--languages','node','--runs','1','--force')
        Assert ($result.returncode -eq 2) 'active OS lock cannot be overridden'
    } finally {$lock.Dispose()}
    $result=Invoke-Runner @('func_arith','--languages','node','--runs','0')
    Assert ($result.returncode -eq 2) 'invalid run count rejected'
    $preview=Join-Path $clone 'not-created.json'
    $result=Invoke-Runner @('func_arith','--languages','node','--dry-run','--output',$preview)
    Assert ($result.returncode -eq 0 -and -not [IO.File]::Exists($preview)) 'dry-run has no report side effects'
    $destination=Join-Path $clone 'keep.json';[IO.File]::WriteAllText($destination,'keep',$script:Utf8)
    $result=Invoke-Runner @('func_arith','--languages','node','--runs','1','--output',$destination)
    Assert ($result.returncode -eq 2 -and [IO.File]::ReadAllText($destination) -eq 'keep') 'prior report never overwritten'
    $parent=Join-Path $scratch 'parent.ps1'
    $safeExe=$hostExe.Replace("'","''")
    $parentScript='$p=Start-Process -FilePath '''+$safeExe+''' -ArgumentList @(''-NoProfile'',''-NonInteractive'',''-Command'',''Start-Sleep -Seconds 30'') -WindowStyle Hidden -PassThru; [Console]::WriteLine($p.Id); Start-Sleep -Seconds 30'
    [IO.File]::WriteAllText($parent,$parentScript,$script:Utf8)
    $result=Run-Process @($hostExe,'-NoProfile','-NonInteractive','-File',$parent) $scratch 3
    Assert ($result.error -like 'timeout*') 'owned parent timed out'
    $childPid=[int]$result.stdout.Trim()
    $child=Get-Process -Id $childPid -ErrorAction SilentlyContinue
    Assert ($null -eq $child -or $child.HasExited) 'timeout killed child process too'
    $shell=Get-Command sh -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $shellPath=if ($null -ne $shell) {$shell.Source} else {'C:\Program Files\Git\bin\sh.exe'}
    if ([IO.File]::Exists($shellPath)) {
        $result=Run-Process @($shellPath,'-n',(Join-Path $script:Root 'run_bench.sh')) $script:Root 10
        if ($result.returncode -ne 0 -and $result.stderr -match 'NtCreateDirectoryObject') {Write-Output 'SKIP SH execution: MSYS is blocked by host sandbox.'}
        else {Assert ($result.returncode -eq 0) ('SH syntax: '+$result.stderr)}
    } else {Write-Output 'SKIP SH execution: POSIX shell unavailable.'}
    Write-Output "PASS: $script:Checks native runner assertions."
} finally {
    if ($null -ne $script:Active) {$script:Active.Dispose()}
    $resolved=[IO.Path]::GetFullPath($scratch)
    if (-not $resolved.StartsWith($tempRoot,[StringComparison]::OrdinalIgnoreCase) -or [IO.Path]::GetFileName($resolved) -notlike 'xcx-native-test-*') {throw 'Unexpected cleanup target'}
    if (Test-Path -LiteralPath $resolved) {Remove-Item -LiteralPath $resolved -Recurse -Force}
}
