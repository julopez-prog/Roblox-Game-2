# Local Studio preview only. No cloud upload, credentials or changes to engine files.
[CmdletBinding()]
param([string]$StudioFolder)
$ErrorActionPreference = 'Stop'
if (!$StudioFolder) {
    $StudioFolder = Get-Process -Name RobloxStudioBeta -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty Path -Unique | ForEach-Object { Split-Path -Parent $_ } | Select-Object -First 1
    if (!$StudioFolder) {
        $StudioFolder = Get-ChildItem -Path "$env:LOCALAPPDATA\Roblox\Versions\*\RobloxStudioBeta.exe" -File |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty DirectoryName
    }
}
if (!$StudioFolder -or !(Test-Path -LiteralPath (Join-Path $StudioFolder 'RobloxStudioBeta.exe'))) {
    throw 'Open Studio or pass its installation directory with -StudioFolder.'
}
$target = Join-Path $StudioFolder 'content\sounds\BarbreakEncore'
New-Item -ItemType Directory -Path $target -Force | Out-Null
foreach ($name in 'RoundhouseMenu','Turnstile','Skyline','AfterHours','Whip','Crack','Cheers','Murmur','Laugh','Roar') {
    $file = Join-Path $PSScriptRoot "$name.ogg"
    $output = Join-Path $target "$name.ogg"
    if (Test-Path -LiteralPath $output) {
        if ((Get-FileHash -LiteralPath $file).Hash -ne (Get-FileHash -LiteralPath $output).Hash) {
            throw "A different file already exists at $output. Move it aside before installing."
        }
    } else {
        Copy-Item -LiteralPath $file -Destination $output
    }
}
Write-Output "Verified ten preview files in $target"
