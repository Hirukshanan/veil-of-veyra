# CI uses disposable signing. The owner's normal export remains in ANDROID_SETUP.md.
param(
    [Parameter(Mandatory)][string]$OutputDirectory,
    [string]$Godot = $env:VEYRA_GODOT,
    [string]$SdkPath = $env:ANDROID_HOME,
    [string]$JavaHome = $env:JAVA_HOME,
    [string]$Templates = $env:VEYRA_ANDROID_TEMPLATES
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if (!$Godot -or !$SdkPath -or !$JavaHome -or !$Templates) {
    throw 'Supply Godot, Android SDK, Java and the matching Android templates.'
}
$SdkPath = (Resolve-Path -LiteralPath $SdkPath).Path
$JavaHome = (Resolve-Path -LiteralPath $JavaHome).Path
$Godot = (Resolve-Path -LiteralPath $Godot).Path
$tools = Join-Path $SdkPath 'build-tools/36.0.0'
$aapt = Join-Path $tools 'aapt.exe'
$signer = Join-Path $tools 'apksigner.bat'
$jar = Join-Path $SdkPath 'platforms/android-36/android.jar'
foreach ($path in @($aapt, $signer, $jar, (Join-Path $JavaHome 'bin/keytool.exe'))) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing Android prerequisite: $path" }
}
$androidCheck = Join-Path $PSScriptRoot 'check_android.ps1'
& pwsh -NoProfile -File $androidCheck -SdkPath $SdkPath -TemplatePath $Templates
if ($LASTEXITCODE -ne 0) { throw 'Android prerequisite check failed.' }
if (@(Get-ChildItem Env: | Where-Object Name -like 'GODOT_ANDROID_KEYSTORE_*').Count) {
    throw 'Clear Android signing environment overrides before this disposable CI build.'
}
if (Test-Path -LiteralPath (Join-Path $project 'export_credentials.cfg')) {
    throw 'Use an isolated checkout without export_credentials.cfg for this disposable CI build.'
}

# This gate and export run serially from the same checkout.
& (Join-Path $PSScriptRoot 'run_ci_checks.ps1') -Godot $Godot -ArtMode Intended

$projectConfig = Get-Content -LiteralPath (Join-Path $project 'project.godot') -Raw
$preset = Get-Content -LiteralPath (Join-Path $project 'export_presets.cfg') -Raw
$version = [regex]::Match($projectConfig, '(?m)^config/version="([^"]+)"').Groups[1].Value
$build = [regex]::Match($preset, '(?m)^version/code=(\d+)').Groups[1].Value
$package = 'com.hirukshanan.veilofveyra.dev'
if (!$version -or !$build -or $preset -notmatch ('(?m)^version/name="' + [regex]::Escape($version) + '"') -or
    $preset -notmatch ('(?m)^package/unique_name="' + [regex]::Escape($package) + '"')) {
    throw 'Project and Android version or package metadata disagree.'
}

if (Test-Path -LiteralPath $OutputDirectory) { throw 'Choose a new APK output directory.' }
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$apk = Join-Path (Resolve-Path -LiteralPath $OutputDirectory).Path "Veil-of-Veyra-$version-$build-ci-debug.apk"
$scratch = Join-Path ([IO.Path]::GetTempPath()) ('veyra-signing-' + [guid]::NewGuid().ToString('N'))
$oldAppData = $env:APPDATA
$oldJava = $env:JAVA_HOME
$oldKeyPassword = $env:VEYRA_EPHEMERAL_KEY_PASSWORD
function GodotPath($path) { return $path.Replace('\','/').Replace('"','\"') }

try {
    $env:APPDATA = $scratch
    $env:JAVA_HOME = $JavaHome
    $godotState = Join-Path $scratch 'Godot'
    $templateDir = Join-Path $godotState 'export_templates/4.7.2.stable'
    New-Item -ItemType Directory -Path $templateDir -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $Templates 'android_debug.apk') -Destination $templateDir
    $key = Join-Path $scratch 'ci-debug.keystore'
    $debugPass = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
    $env:VEYRA_EPHEMERAL_KEY_PASSWORD = $debugPass
    & (Join-Path $JavaHome 'bin/keytool.exe') -genkeypair -keystore $key -storetype JKS -storepass:env VEYRA_EPHEMERAL_KEY_PASSWORD -keypass:env VEYRA_EPHEMERAL_KEY_PASSWORD -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 30 -dname 'CN=Veil of Veyra CI Debug' *> $null
    if ($LASTEXITCODE -ne 0) { throw 'Could not create the disposable debug key.' }
    @"
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$(GodotPath $JavaHome)"
export/android/android_sdk_path = "$(GodotPath $SdkPath)"
export/android/debug_keystore = "$(GodotPath $key)"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "$debugPass"
"@ | Set-Content -LiteralPath (Join-Path $godotState 'editor_settings-4.7.tres')
    $clock = [Diagnostics.Stopwatch]::StartNew()
    # Godot can print its apksigner command. Keep raw exporter output out of logs.
    $exportOutput = & $Godot --headless --path $project --export-debug 'Android Debug' $apk 2>&1
    if ($LASTEXITCODE -ne 0 -or ($exportOutput -match '^\s*(?:ERROR|SCRIPT ERROR|SHADER ERROR):') -or
        !(Test-Path -LiteralPath $apk -PathType Leaf)) {
        throw 'Godot Android export failed or reported errors. Inspect privately in an isolated local export.'
    }

    $certificate = Join-Path $scratch 'ci-debug.der'
    & (Join-Path $JavaHome 'bin/keytool.exe') -exportcert -keystore $key -storepass:env VEYRA_EPHEMERAL_KEY_PASSWORD -alias androiddebugkey -file $certificate *> $null
    if ($LASTEXITCODE -ne 0) { throw 'Could not verify the disposable certificate.' }
    $expectedCert = (Get-FileHash -LiteralPath $certificate -Algorithm SHA256).Hash
    $signature = & $signer verify --verbose --print-certs $apk
    if ($LASTEXITCODE -ne 0 -or !$signature -or
        $signature -notcontains "Signer #1 certificate SHA-256 digest: $expectedCert") {
        throw 'APK signature does not match the disposable CI certificate.'
    }
    $signature | Where-Object { $_ -match '^(Verifies$|Verified using|Number of signers:)' } | Write-Output
    $badging = & $aapt dump badging $apk
    if ($LASTEXITCODE -ne 0 -or !$badging -or
        $badging[0] -notlike "package: name='$package' versionCode='$build' versionName='$version'*" -or
        "native-code: 'arm64-v8a'" -notin $badging -or
        "application-label:'Veil of Veyra'" -notin $badging) { throw 'APK metadata verification failed.' }
    $zip = [IO.Compression.ZipFile]::OpenRead($apk)
    try {
        if (!$zip.GetEntry('AndroidManifest.xml') -or !$zip.GetEntry('lib/arm64-v8a/libgodot_android.so') -or
            !$zip.GetEntry('assets/project.binary')) { throw 'APK lacks required Android or Godot payload files.' }
        foreach ($entry in $zip.Entries) {
            if ($entry.FullName -like '*Dire_Wolf_Lite.glb' -or $entry.FullName -like '*.keystore') {
                throw 'APK contains a standalone licensed source or signing material.'
            }
            $entryStream = $entry.Open()
            try { $entryStream.CopyTo([IO.Stream]::Null) } finally { $entryStream.Dispose() }
        }
    } finally { $zip.Dispose() }

    $size = (Get-Item -LiteralPath $apk).Length
    $hash = (Get-FileHash -LiteralPath $apk -Algorithm SHA256).Hash
    $revision = git -C $project rev-parse HEAD
    $summary = @(
        "Android debug $version ($build), ARM64, $package",
        "Source revision $revision",
        ('Verified APK, {0} bytes, {1:N1}s for export and verification' -f $size, $clock.Elapsed.TotalSeconds),
        "SHA-256 $hash",
        'Disposable signing certificate. Use a spare test device or profile. Installed apps signed with another key cannot be updated by this artifact.'
    )
    $summary | Set-Content -LiteralPath (Join-Path $OutputDirectory 'build-summary.txt')
    $summary | Write-Output
    if ($env:GITHUB_STEP_SUMMARY) { Add-Content -LiteralPath $env:GITHUB_STEP_SUMMARY $summary }
} finally {
    $env:APPDATA = $oldAppData
    $env:JAVA_HOME = $oldJava
    $env:VEYRA_EPHEMERAL_KEY_PASSWORD = $oldKeyPassword
    if (Test-Path -LiteralPath $scratch) {
        $resolved = (Resolve-Path -LiteralPath $scratch).Path
        $expected = Join-Path (Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).Path (Split-Path -Leaf $scratch)
        if ($resolved -ne $expected) { throw 'Unexpected signing directory. Inspect it on the isolated runner.' }
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
