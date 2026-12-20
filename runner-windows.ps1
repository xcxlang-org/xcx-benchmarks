# Native PowerShell implementation shared only by run_bench.ps1.
function Log([string]$Text) { [Console]::Error.WriteLine($Text) }
function Field($Object, [string]$Name, $Default = $null) {
    if ($null -eq $Object) { return $Default }
    if ($Object -is [Collections.IDictionary]) {
        if ($Object.Contains($Name)) { return $Object[$Name] }
    } else {
        $property=$Object.PSObject.Properties[$Name]
        if ($null -ne $property) { return $property.Value }
    }
    return $Default
}
function New-List { return ,(New-Object 'Collections.Generic.List[object]') }
function Keys($Object) { return @($Object.PSObject.Properties.Name) }
function Now { return [DateTime]::UtcNow.ToString('o') }
function Quote-Argument([string]$Text) {
    if ($Text.Length -gt 0 -and $Text -notmatch '[\s"]') { return $Text }
    return '"' + [regex]::Replace([regex]::Replace($Text, '(\\*)"', '$1$1\"'), '(\\+)$', '$1$1') + '"'
}
function Run-Process([string[]]$Command, [string]$WorkingDirectory, [double]$Timeout, [string]$CompilerDirectory = '', [hashtable]$EnvironmentOverrides = @{}) {
    if (-not ('XcxBenchJob' -as [type])) { Add-Type -Path (Join-Path $script:Root 'runner-process.cs') }
    $timer=[Diagnostics.Stopwatch]::StartNew()
    $result=[ordered]@{command=@($Command);cwd=$WorkingDirectory;returncode=$null;stdout='';stderr='';elapsed_seconds=0.0;error=$null}
    $owned=$null
    try {
        $info=New-Object Diagnostics.ProcessStartInfo
        $info.FileName=$Command[0]
        $info.Arguments=(@($Command | Select-Object -Skip 1 | ForEach-Object { Quote-Argument $_ }) -join ' ')
        $info.WorkingDirectory=$WorkingDirectory
        $info.UseShellExecute=$false; $info.CreateNoWindow=$true
        $info.RedirectStandardOutput=$true; $info.RedirectStandardError=$true; $info.RedirectStandardInput=$true
        $info.StandardOutputEncoding=$script:Utf8; $info.StandardErrorEncoding=$script:Utf8
        $info.EnvironmentVariables['MSBUILDDISABLENODEREUSE']='1'
        $info.EnvironmentVariables['DOTNET_CLI_TELEMETRY_OPTOUT']='1'
        foreach ($key in $EnvironmentOverrides.Keys) {$info.EnvironmentVariables[$key]=[string]$EnvironmentOverrides[$key]}
        if ($CompilerDirectory) { $info.EnvironmentVariables['PATH']=$CompilerDirectory+';'+$env:PATH }
        $owned=New-Object XcxBenchJob($info); $script:Active=$owned
        $p=$owned.Process; $p.StandardInput.Close()
        $outTask=$p.StandardOutput.ReadToEndAsync(); $errTask=$p.StandardError.ReadToEndAsync()
        while (-not $p.WaitForExit(100)) {
            if ($timer.Elapsed.TotalSeconds -ge $Timeout) { $result.error="timeout after $Timeout seconds"; break }
        }
        $owned.Stop(); [void]$p.WaitForExit(5000)
        $result.stdout=$outTask.GetAwaiter().GetResult(); $result.stderr=$errTask.GetAwaiter().GetResult()
        $result.returncode=$p.ExitCode
    } catch { $result.error=$_.Exception.Message }
    finally {
        if ($null -ne $owned) {$owned.Dispose()}
        $script:Active=$null; $result.elapsed_seconds=$timer.Elapsed.TotalSeconds
    }
    return $result
}
function Get-CpythonRegistryInstallations {
    # PEP 514 registrations: per-user/system, both registry views, all distributors.
    foreach ($hive in @([Microsoft.Win32.RegistryHive]::CurrentUser,[Microsoft.Win32.RegistryHive]::LocalMachine)) {
        foreach ($view in @([Microsoft.Win32.RegistryView]::Registry64,[Microsoft.Win32.RegistryView]::Registry32)) {
            $base=$null;$python=$null
            try {
                $base=[Microsoft.Win32.RegistryKey]::OpenBaseKey($hive,$view)
                $python=$base.OpenSubKey('Software\Python')
                if ($null -eq $python) {continue}
                foreach ($company in $python.GetSubKeyNames()) {
                    if ($company -eq 'PyLauncher') {continue}
                    $companyKey=$python.OpenSubKey($company)
                    if ($null -eq $companyKey) {continue}
                    try {
                        foreach ($tag in $companyKey.GetSubKeyNames()) {
                            $install=$companyKey.OpenSubKey($tag+'\InstallPath')
                            if ($null -eq $install) {continue}
                            try {
                                # This resolver returns executable paths, not command strings.
                                if ($install.GetValue('ExecutableArguments')) {continue}
                                $executable=$install.GetValue('ExecutablePath')
                                if ($executable -is [string] -and $executable) {$executable}
                                elseif ($company -eq 'PythonCore') {
                                    $directory=$install.GetValue('')
                                    if ($directory -is [string] -and $directory) {Join-Path $directory 'python.exe'}
                                }
                            } finally {$install.Dispose()}
                        }
                    } finally {$companyKey.Dispose()}
                }
            } catch [System.Security.SecurityException] {
                continue
            } catch [System.UnauthorizedAccessException] {
                continue
            } finally {
                if ($null -ne $python) {$python.Dispose()}
                if ($null -ne $base) {$base.Dispose()}
            }
        }
    }
}
function Get-CpythonInstallations {
    # Include install-manager and traditional installers, even without PATH aliases.
    $localRoots=@($env:LOCALAPPDATA,[Environment]::GetFolderPath('LocalApplicationData'))
    foreach ($profilePath in @($env:USERPROFILE,[Environment]::GetFolderPath('UserProfile'))) {
        if ($profilePath) {$localRoots += Join-Path $profilePath 'AppData\Local'}
    }
    $patterns=@()
    foreach ($localRoot in @($localRoots | Where-Object {$_} | Select-Object -Unique)) {
        $escapedRoot=[Management.Automation.WildcardPattern]::Escape($localRoot)
        $patterns += Join-Path $escapedRoot 'Python\pythoncore-*\python.exe'
        $patterns += Join-Path $escapedRoot 'Programs\Python\Python*\python.exe'
    }
    foreach ($programRoot in @($env:ProgramFiles,${env:ProgramFiles(x86)}) | Where-Object {$_}) {
        $patterns += Join-Path ([Management.Automation.WildcardPattern]::Escape($programRoot)) 'Python*\python.exe'
    }
    foreach ($pattern in $patterns) {
        Get-Item -Path $pattern -ErrorAction SilentlyContinue |
            Where-Object {-not $_.PSIsContainer} | Sort-Object FullName -Descending |
            ForEach-Object {$_.FullName}
    }
    Get-CpythonRegistryInstallations
}
function Read-PythonLauncherPaths([string]$Text) {
    foreach ($line in ($Text -split '\r?\n')) {
        $match=[regex]::Match($line,'(?<path>(?:[A-Za-z]:[\\/]|\\\\)[^\r\n]*\.exe)"?\s*$',[Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($match.Success) {$match.Groups['path'].Value}
    }
}
function Get-CpythonLauncherCandidates {
    $seen=@{}
    foreach ($name in @('py','pymanager')) {
        foreach ($launcher in @(Get-Command -Name $name -CommandType Application -All -ErrorAction SilentlyContinue)) {
            if ($seen.ContainsKey($launcher.Source)) {continue};$seen[$launcher.Source]=$true
            # Listing installed runtimes never requests installation or executes a script.
            $listing=Run-Process @($launcher.Source,'-0p') $script:Root 5
            if ($listing.error -or $listing.returncode -ne 0) {continue}
            Read-PythonLauncherPaths ($listing.stdout+[Environment]::NewLine+$listing.stderr)
        }
    }
}
function Test-PythonImplementation([string]$Path,[string]$Name) {
    $probe=Run-Process @($Path,'-c','import platform,sys; print(platform.python_implementation()); print(sys.version_info.major)') $script:Root 5 -EnvironmentOverrides @{PYTHON_MANAGER_AUTOMATIC_INSTALL='false'}
    $identity=if ($Name -eq 'python') {'CPython'} else {'PyPy'}
    return -not ($probe.error -or $probe.returncode -ne 0 -or ($probe.stdout.Trim() -replace '\r','') -ne ($identity+[char]10+'3'))
}
function Find-ToolCandidate([string]$Name,[string[]]$Candidates,[bool]$Explicit,[hashtable]$Seen) {
    foreach ($candidate in $Candidates) {
        foreach ($found in @(Get-Command -Name $candidate -CommandType Application -All -ErrorAction SilentlyContinue)) {
            if ($Seen.ContainsKey($found.Source)) {continue}
            if ($Name -in @('python','pypy')) {
                if (-not $Explicit -and (Split-Path $found.Source) -match 'Microsoft\\WindowsApps$') {continue}
                $Seen[$found.Source]=$true
                if (-not (Test-PythonImplementation $found.Source $Name)) {continue}
            }
            return $found.Source
        }
    }
    return $null
}
function Resolve-Tool([string]$Name) {
    if ($script:Tools.ContainsKey($Name)) {return $script:Tools[$Name]}
    $overrideName=Field $script:Config.tool_overrides $Name
    $override=if ($overrideName) {[Environment]::GetEnvironmentVariable($overrideName)} else {$null}
    $candidates=@(if ($override) {$override} else {Field $script:Config.tool_aliases $Name @($Name)})
    $seen=@{}
    $resolved=Find-ToolCandidate $Name $candidates ([bool]$override) $seen
    if (-not $resolved -and $Name -eq 'python' -and -not $override) {
        $resolved=Find-ToolCandidate $Name @(Get-CpythonInstallations) $false $seen
        if (-not $resolved) {$resolved=Find-ToolCandidate $Name @(Get-CpythonLauncherCandidates) $false $seen}
    }
    # Working Store aliases remain usable after direct executables have been tried.
    if (-not $resolved -and $Name -in @('python','pypy') -and -not $override) {
        $resolved=Find-ToolCandidate $Name $candidates $true $seen
    }
    if ($resolved) {$script:Tools[$Name]=$resolved;return $resolved}
    throw "Required tool unavailable: $Name"
}
function Lang-Directory($Cfg,[string]$Lang) {
    $directory=if ($Lang -eq 'xcx-no-jit') {'xcx'} else {$Lang}
    return Join-Path (Join-Path (Join-Path $script:Root 'Benchmarks') $Cfg.dir) $directory
}
function Source-File($Cfg,[string]$Lang,[string]$Bench) {
    $stem=if ($Lang -eq 'java') {Field $Cfg.java_class $Bench $Bench} else {$Bench}
    if ($Lang -eq 'gleam') {$stem='src/'+(Field $Cfg.gleam_module $Bench $Bench)}
    return Join-Path (Lang-Directory $Cfg $Lang) ($stem+'.'+(Field $script:Config.languages $Lang).ext)
}
function Build-Command($Cfg,[string]$Lang,[string]$Bench) {
    $directory=Lang-Directory $Cfg $Lang; $source=Source-File $Cfg $Lang $Bench
    if ($Lang -eq 'csharp') {
        $project=Join-Path $directory ".bench_build/$Bench/$Bench.csproj"
        return @('dotnet','build',$project,'-c','Release','-o',(Join-Path (Split-Path $project) 'out'),
            '-p:UseAppHost=false','-p:UseSharedCompilation=false','--disable-build-servers')
    }
    if ($Lang -eq 'gleam') {return @('gleam','build')}
    if ($Lang -eq 'java') {return @('javac',[IO.Path]::GetFileName($source))}
    if ($Lang -eq 'erlang') {
        $module=Field $Cfg.erlang_module $Bench $Bench
        if ($module -ne $Bench) {$source=Join-Path $directory ".bench_build/$module.erl"}
        return @('erlc','-o',$directory,$source)
    }
    $overrides=Field $script:Config.compile_overrides $Cfg.dir
    $template=Field $overrides $Lang (Field $script:Config.compilers $Lang)
    return @($template | ForEach-Object {$_.Replace('{src}',[IO.Path]::GetFileName($source)).Replace('{out}',"$Bench.exe")})
}
function Build-Language($Cfg,[string]$Lang,$Record) {
    if ($Lang -notin @('csharp','gleam') -and $null -eq (Field $script:Config.compilers $Lang)) {return}
    foreach ($bench in $Cfg.bench_files) {
        $source=Source-File $Cfg $Lang $bench
        if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {throw "Missing source: $source"}
        if ($Lang -eq 'csharp') {
            $project=Join-Path (Lang-Directory $Cfg $Lang) ".bench_build/$bench/$bench.csproj"
            [void][IO.Directory]::CreateDirectory((Split-Path $project))
            $escaped=[Security.SecurityElement]::Escape($source)
            $xml='<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net10.0</TargetFramework><EnableDefaultCompileItems>false</EnableDefaultCompileItems></PropertyGroup><ItemGroup><Compile Include="'+$escaped+'" /></ItemGroup></Project>'
            [IO.File]::WriteAllText($project,$xml,$script:Utf8)
        }
        if ($Lang -eq 'erlang') {
            $module=Field $Cfg.erlang_module $bench $bench
            if ($module -ne $bench) {
                $target=Join-Path (Lang-Directory $Cfg $Lang) ".bench_build/$module.erl"
                [void][IO.Directory]::CreateDirectory((Split-Path $target))
                Copy-Item -LiteralPath $source -Destination $target -Force
            }
        }
        $command=@(Build-Command $Cfg $Lang $bench); $command[0]=Resolve-Tool $command[0]
        Log ('[BUILD] '+$Lang+': '+($command -join ' '))
        $result=Run-Process $command (Lang-Directory $Cfg $Lang) $script:Options.compile_timeout
        $Record.compilation.Add($result)
        if ($result.error -or $result.returncode -ne 0) {throw "Build failed: $Lang/$bench; $($result.error) exit=$($result.returncode); $($result.stderr)"}
        if ($Lang -eq 'gleam') {break}
    }
}
function Run-Command($Cfg,[string]$Lang,[string]$Bench) {
    $directory=Lang-Directory $Cfg $Lang; $template=@((Field $script:Config.languages $Lang).run)
    if ($template[0] -eq '@exe') {
        $path=Join-Path $directory "$Bench.exe"
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {throw "Missing binary: $path"}
        return @($path)
    }
    if ($template[0] -eq '@csharp') {
        $paths=@((Join-Path $directory ".bench_build/$Bench/out/$Bench.dll"),(Join-Path $directory "$Bench.dll"),(Join-Path $directory 'bin/Release/net10.0/main.dll'))
        $binary=$paths | Where-Object {Test-Path -LiteralPath $_ -PathType Leaf} | Select-Object -First 1
        if (-not $binary) {throw "Missing C# assembly for $Bench; compile first"}
        return @((Resolve-Tool 'dotnet'),$binary)
    }
    if (-not (Test-Path -LiteralPath (Source-File $Cfg $Lang $Bench) -PathType Leaf)) {throw "Missing source for $Lang/$Bench"}
    $module=Field (Field $Cfg $(if ($Lang -eq 'erlang') {'erlang_module'} else {'gleam_module'})) $Bench $Bench
    $class=Field $Cfg.java_class $Bench $Bench
    $command=@($template | ForEach-Object {$_.Replace('{bf}',$Bench).Replace('{module}',$module).Replace('{cls}',$class)})
    if ($script:Options.newest -and $Lang -like 'xcx*') {
        $command[0]=Xcx-Executable
    }
    $command[0]=Resolve-Tool $command[0]; return $command
}
function Xcx-Executable {
    if ($env:XCX_NEWEST_EXE) {return $env:XCX_NEWEST_EXE}
    return Join-Path (Split-Path $script:Root) 'xcx5.0a_workspace/target/release/xcx.exe'
}
function Runtime-Tool([string]$Lang,$Info) {
    if ($script:Options.newest -and $Lang -like 'xcx*') {return Xcx-Executable}
    return $Info.run[0]
}
function Metric-Keys($Cfg,[string]$Bench) {
    switch ($Cfg.kind) {'main' {return @('fib','lcg','sieve','json')}; 'func' {return @('cross_func','inline_arith','array_alloc')}; default {return @($Bench)}}
}
function Parse-Metrics($Cfg,[string]$Lang,[string]$Bench,[string]$Text) {
    $number='(\d+(?:[.,]\d*)?(?:[eE][+-]?\d+)?)'
    $patterns=switch ($Cfg.kind) {
        'main' {@{fib="fib\(30\):\s*$number\s*ms";lcg="lcg\(100m\):\s*$number\s*ms";sieve="sieve:\s*$number\s*ms";json="json:\s*$number\s*ms"}}
        'func' {@{cross_func="cross_func(?: 1M)?:\s*$number\s*ms";inline_arith="inline_arith(?: 1M)?:\s*$number\s*ms";array_alloc="array_alloc(?:_1m)?:\s*$number\s*ms"}}
        'loop' {@{$Bench="\[\d+\]\s+[^:]+:\s*$number\s*ms"}}
    }
    $metrics=@{}
    foreach ($key in $patterns.Keys) {
        $match=[regex]::Match($Text,$patterns[$key],[Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($match.Success) {
            $value=[double]::Parse($match.Groups[1].Value.Replace(',','.'),[Globalization.CultureInfo]::InvariantCulture)
            if ([double]::IsInfinity($value) -or [double]::IsNaN($value) -or $value -lt 0) {throw "Invalid timing: $key"}
            $metrics[$key]=$value
        } elseif ($key -eq 'json' -and -not (Field $script:Config.languages $Lang).json_stdlib -and $Text -match '(?i)json:\s*N/A|BRAK W STDLIB|Penalty Applied') {
            $metrics[$key]='N/A'
        } else {throw "Missing or invalid timing: $key"}
    }
    return $metrics
}
function Statistics($Values) {
    $numbers=@($Values | Where-Object {$_ -is [double] -or $_ -is [int] -or $_ -is [long] -or $_ -is [decimal]} | Sort-Object)
    if ($numbers.Count -eq 0) {return @{count=$Values.Count;kind='not_available'}}
    $mean=($numbers | Measure-Object -Average).Average; $n=$numbers.Count
    $median=if ($n%2) {$numbers[[int][Math]::Floor($n/2)]} else {($numbers[$n/2-1]+$numbers[$n/2])/2}
    $stdev=$null
    if ($n -gt 1) {$sum=0.0;foreach ($v in $numbers) {$sum += [Math]::Pow($v-$mean,2)};$stdev=[Math]::Sqrt($sum/($n-1))}
    return @{count=$n;mean_ms=$mean;median_ms=$median;min_ms=$numbers[0];max_ms=$numbers[-1];stdev_ms=$stdev;
        cv=$(if ($null -ne $stdev -and $mean -gt 0) {$stdev/$mean} else {$null})}
}
function Save-Report {
    if ($null -eq $script:ReportPath) {return}
    $temporary=$script:ReportPath+'.tmp.'+$PID
    $backup=$temporary+'.previous'
    try {
        [IO.File]::WriteAllText($temporary,($script:Report | ConvertTo-Json -Depth 100),$script:Utf8)
        if ([IO.File]::Exists($script:ReportPath)) {[IO.File]::Replace($temporary,$script:ReportPath,$backup)}
        else {[IO.File]::Move($temporary,$script:ReportPath)}
    } finally {
        if ([IO.File]::Exists($temporary)) {[IO.File]::Delete($temporary)}
        if ([IO.File]::Exists($backup)) {[IO.File]::Delete($backup)}
    }
}
function Format-Time($Value,[bool]$Penalty=$false) {
    if ($null -eq $Value -or $Value -is [string]) {return 'N/A'}
    return $Value.ToString('F3',[Globalization.CultureInfo]::InvariantCulture)+$(if ($Penalty) {'*'} else {''})
}
function Render-Suite($Cfg,$Suite) {
    $keys=@(Metric-Keys $Cfg $Cfg.bench_files[0]); if ($Cfg.kind -eq 'loop') {$keys=@($Cfg.bench_files)}
    $ratios=@()
    if ($Cfg.kind -eq 'main') {
        foreach ($entry in $Suite.languages) {
            $m=$entry.metrics
            if ((Field $script:Config.languages $entry.language).json_stdlib -and @('fib','lcg','sieve','json' | Where-Object {$null -eq $m[$_] -or $m[$_] -is [string] -or $m[$_] -le 0}).Count -eq 0) {
                $ratios += $m.json/[Math]::Pow($m.fib*$m.lcg*$m.sieve,1.0/3)
            }
        }
    }
    $baseline=if ($ratios.Count) {(Statistics $ratios).median_ms} else {$null}
    $rows=New-List
    foreach ($entry in $Suite.languages) {
        $m=@{};foreach ($key in $keys) {$m[$key]=Field $entry.metrics $key};$penalty=$false
        if ($Cfg.kind -eq 'main' -and -not (Field $script:Config.languages $entry.language).json_stdlib) {
            $m.json=$null
            if ($null -ne $baseline -and @('fib','lcg','sieve' | Where-Object {$null -eq $m[$_] -or $m[$_] -is [string] -or $m[$_] -le 0}).Count -eq 0) {
                $m.json=[Math]::Pow($m.fib*$m.lcg*$m.sieve,1.0/3)*$baseline*$script:Config.json_penalty_multiplier;$penalty=$true
            }
        }
        $aggregate=$null
        if (@($keys | Where-Object {$null -eq $m[$_] -or $m[$_] -is [string] -or $m[$_] -le 0}).Count -eq 0) {
            if ($Cfg.kind -eq 'loop') {$aggregate=($keys | ForEach-Object {$m[$_]} | Measure-Object -Sum).Sum}
            else {$product=1.0;foreach ($key in $keys) {$product *= $m[$key]};$aggregate=[Math]::Pow($product,1.0/$keys.Count)}
        }
        $entry.reported_metrics=$m;$entry.json_penalty=$penalty
        $rows.Add(@{name=$entry.language;category=$entry.category;metrics=$m;aggregate=$aggregate;penalty=$penalty})
    }
    $sorted=@($rows | Sort-Object @{Expression={if ($null -eq $_.aggregate) {[double]::PositiveInfinity} else {$_.aggregate}}},name)
    $fastest=$sorted | Where-Object {$null -ne $_.aggregate} | Select-Object -First 1
    Write-Output ([char]10+"### $($Suite.name) (bench v$($script:Config.bench_version))")
    Write-Output ('| Rank | Language | Category | '+($keys -join ' (ms) | ')+' (ms) | Aggregate (ms) | Relative |')
    Write-Output ('| '+((@('---')*($keys.Count+5)) -join ' | ')+' |')
    $rank=0
    foreach ($row in $sorted) {
        $rank++;$cells=@($keys | ForEach-Object {Format-Time $row.metrics[$_] ($row.penalty -and $_ -eq 'json')})
        $relative=if ($null -ne $fastest -and $null -ne $row.aggregate) {($row.aggregate/$fastest.aggregate).ToString('F2',[Globalization.CultureInfo]::InvariantCulture)+'x'} else {'N/A'}
        Write-Output "| $rank | $($row.name) | $($row.category) | $($cells -join ' | ') | $(Format-Time $row.aggregate) | $relative |"
    }
    if ($Cfg.kind -eq 'main') {Write-Output '`*` = calculated stdlib JSON penalty, not a measured parsing time.'}
}
function Canonical-Language([string]$Name) {
    $found=@(Keys $script:Config.languages | Where-Object {$_ -ieq $Name})
    if ($found.Count -ne 1) {throw "Unknown language: $Name"}
    return $found[0]
}
