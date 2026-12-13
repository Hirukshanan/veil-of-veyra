# Requires PowerShell 7 and the Godot standard Windows console executable.
param(
    [string]$Godot = $env:VEYRA_GODOT,
    [ValidateSet('Intended','Fallback')][string]$ArtMode = 'Intended',
    [string]$OutputRoot = ([IO.Path]::GetTempPath()),
    [switch]$ImportOnly
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if (!$IsWindows) { throw 'This validation runner uses Windows APPDATA isolation.' }
if (!$Godot) { $Godot = (Get-Command godot -CommandType Application).Source }
$Godot = (Resolve-Path -LiteralPath $Godot).Path
$version = (& $Godot --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $version -ne '4.7.2.stable.official.ed1daf0bf') {
    throw "Expected standard Godot 4.7.2 official ed1daf0bf. Found $version."
}

$gitRows = @(git -C $project lfs ls-files --long)
if ($LASTEXITCODE -ne 0 -or $gitRows.Count -eq 0) { throw 'Git LFS metadata is missing.' }
git -C $project lfs fsck --objects
if ($LASTEXITCODE -ne 0) { throw 'Git LFS object validation failed. Run git lfs pull.' }
$bytes = 0L
foreach ($row in $gitRows) {
    if ($row -notmatch '^([a-f0-9]{64}) [*-] (.+)$') { throw 'Unexpected Git LFS listing.' }
    $expected = $Matches[1]
    $path = Join-Path $project $Matches[2]
    $item = Get-Item -LiteralPath $path
    if ((Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash -ne $expected) {
        throw "Unhydrated or altered LFS file: $($Matches[2]). Run git lfs pull."
    }
    $bytes += $item.Length
}
Write-Output "Verified $($gitRows.Count) hydrated Git LFS files ($bytes bytes)."

$wolfRelative = 'assets/characters/literock/Dire_Wolf_Lite.glb'
$wolf = Join-Path $project $wolfRelative
git -C $project check-ignore -q -- $wolfRelative
if ($LASTEXITCODE -ne 0) { throw 'The standalone licensed wolf model must be ignored by Git.' }
if (Test-Path -LiteralPath $wolf) {
    if ($ArtMode -eq 'Fallback') { throw 'Fallback checks require a checkout without the standalone wolf model.' }
    $stream = [IO.File]::OpenRead($wolf)
    try {
        $magic = [byte[]]::new(4)
        if ($stream.Read($magic,0,4) -ne 4 -or [Text.Encoding]::ASCII.GetString($magic) -cne 'glTF') {
            throw 'The licensed wolf dependency is not a GLB.'
        }
    } finally { $stream.Dispose() }
} elseif ($ArtMode -eq 'Intended') {
    throw 'Install the local licensed wolf model as described in assets/characters/literock/README.md.'
}
if ($ArtMode -eq 'Fallback' -and (Test-Path -LiteralPath "$wolf.import")) {
    throw 'Remove the wolf GLB import sidecar from the disposable fallback checkout before import. See docs/CI.md.'
}
Write-Output "Art mode: $ArtMode"
if ($ArtMode -eq 'Fallback') {
    Write-Output 'Coverage uses the procedural wolf fallback. Intended art acceptance and Android export require the licensed model.'
}

$run = Join-Path $OutputRoot ('veyra-ci-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $run -Force | Out-Null
Write-Output "Isolated validation profiles and logs: $run"
$clock = [Diagnostics.Stopwatch]::StartNew()

function Invoke-GodotCheck($name, $seconds, $arguments, $pass = '') {
    $profile = Join-Path $run $name
    New-Item -ItemType Directory -Path $profile | Out-Null
    $start = [Diagnostics.ProcessStartInfo]::new($Godot)
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.WorkingDirectory = $project
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.Environment['APPDATA'] = $profile
    $start.Environment['VEYRA_TEST'] = '1'
    $start.Environment['VEYRA_ART_MODE'] = $ArtMode
    foreach ($argument in (@('--headless','--path',$project) + $arguments)) {
        $start.ArgumentList.Add([string]$argument)
    }
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $process = [Diagnostics.Process]::Start($start)
    try {
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        $finished = $process.WaitForExit(1000 * $seconds)
        if (!$finished) { $process.Kill($true); $process.WaitForExit() }
        $log = $stdout.GetAwaiter().GetResult() + $stderr.GetAwaiter().GetResult()
        $logPath = Join-Path $profile 'godot.log'
        [IO.File]::WriteAllText($logPath, $log)
        if (!$finished) { throw "$name timed out after ${seconds}s. See $logPath." }
        $hasPass = $pass -and $log -match ('(?m)^' + [regex]::Escape($pass))
        $errors = @($log -split '\r?\n' | Where-Object { $_ -match '(?i)^\s*(?:ERROR:|SCRIPT ERROR:|SHADER ERROR:|Parse Error:|Fatal error:|CrashHandlerException:|handle_crash:)' })
        $warnings = @($log -split '\r?\n' | Where-Object { $_ -match '^WARNING:' } | Select-Object -Unique)
        foreach ($warning in $warnings) { Write-Output "$name $warning" }
        if ($errors.Count) { $errors | Write-Output }
        if ($process.ExitCode -ne 0 -or $errors.Count -or ($pass -and !$hasPass)) {
            throw "$name failed (exit $($process.ExitCode), final PASS found: $([bool]$hasPass)). See $logPath."
        }
        if ($hasPass) { $log -split '\r?\n' | Where-Object { $_.StartsWith($pass) } | Write-Output }
        Write-Output ('{0} passed in {1:N1}s' -f $name, $timer.Elapsed.TotalSeconds)
    } finally { $process.Dispose() }
}

Invoke-GodotCheck import 900 @('--import')
if (!$ImportOnly) {
    $checks = @(
        @('ci_chapter_startup', 60, 'PASS Chapter I startup'),
        @('settings_check', 60, 'PASS: settings controls, pause'),
        @('chapter_tutorial_check', 30, 'PASS Chapter I tutorial:'),
        @('combat_fairness_check', 60, 'PASS: Chapter I contact deduplication'),
        @('cursed_bear_combat_check', 60, 'PASS: detection, chase, range and repeat rules'),
        @('dragon_bridge_check', 60, 'PASS physical edge blocking'),
        @('chapter_one_economy_check', 60, 'PASS Bear and finale award six gems total'),
        @('chapter_store_check', 60, 'PASS touch tabs, selection'),
        @('chapter_armory_mobile_check', 60, 'PASS full layout, safe areas'),
        @('chapter_armory_upgrade_validation', 60, 'PASS immediate retry, feedback ownership'),
        @('save_check', 60, 'PASS: legacy migration, world validation'),
        @('autosave_check', 60, 'PASS: 180ms disk latency'),
        @('character_progression_check', 60, 'PASS Chapter I XP foundation'),
        @('investigation_check', 60, 'PASS Chapter I investigation'),
        @('opening_polish_check', 60, 'PASS opening polish'),
        @('treasure_cache_check', 60, 'PASS H01 treasure:'),
        @('western_rise_check', 60, 'PASS Western Rise puzzle:'),
        @('warden_evacuation_check', 60, 'PASS Warden evacuation:')
    )
    $failedChecks = [Collections.Generic.List[string]]::new()
    foreach ($check in $checks) {
        $name, $fps, $pass = $check
        try {
            Invoke-GodotCheck $name 300 @('--verbose', '--fixed-fps', $fps, '--quit-after', 8500, '--script', "res://tests/$name.gd") $pass
        } catch {
            $failedChecks.Add($name)
            Write-Output $_.Exception.Message
        }
    }
    if ($failedChecks.Count) { throw "Regression checks failed: $($failedChecks -join ', ')." }
}
$summary = 'Godot {0}, {1} art, {2:N1}s' -f $version, $ArtMode, $clock.Elapsed.TotalSeconds
Write-Output $summary
if ($env:GITHUB_STEP_SUMMARY) { Add-Content -LiteralPath $env:GITHUB_STEP_SUMMARY "Validation passed — $summary" }
