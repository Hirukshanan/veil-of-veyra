param(
    [Parameter(Mandatory)][string]$Directory,
    [switch]$Android
)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $Directory -Force | Out-Null
$Directory = (Resolve-Path -LiteralPath $Directory).Path
$release = 'https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable'

function Get-VerifiedArchive($name, $sha256) {
    $file = Join-Path $Directory $name
    Invoke-WebRequest -Uri "$release/$name" -OutFile $file
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $sha256) {
        throw "Godot download checksum mismatch: $name"
    }
    return $file
}

$archive = Get-VerifiedArchive 'Godot_v4.7.2-stable_win64.exe.zip' '731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953'
Expand-Archive -LiteralPath $archive -DestinationPath $Directory
$godot = Join-Path $Directory 'Godot_v4.7.2-stable_win64_console.exe'
if ((& $godot --version | Out-String).Trim() -ne '4.7.2.stable.official.ed1daf0bf') {
    throw 'Installed Godot does not match the standard engine pin.'
}
Remove-Item -LiteralPath $archive

if ($Android) {
    $archive = Get-VerifiedArchive 'Godot_v4.7.2-stable_export_templates.tpz' 'f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011'
    tar -xf $archive -C $Directory templates/android_debug.apk templates/android_release.apk
    if ($LASTEXITCODE -ne 0) { throw 'Could not extract the verified Android templates.' }
    Remove-Item -LiteralPath $archive
    if ($env:GITHUB_ENV) { Add-Content -LiteralPath $env:GITHUB_ENV "VEYRA_ANDROID_TEMPLATES=$Directory/templates" }
}
if ($env:GITHUB_ENV) { Add-Content -LiteralPath $env:GITHUB_ENV "VEYRA_GODOT=$godot" }
Write-Output $godot
