param(
    [string]$GameWin64 = "C:\Program Files (x86)\Steam\steamapps\common\ContractVille\ContractVille\Binaries\Win64"
)

$proj = Split-Path -Parent $PSScriptRoot
$stage = Join-Path $proj "release\staging"
$zipOut = Join-Path $proj "release\ContractVille-10Players-Mod.zip"

if (-not (Test-Path (Join-Path $GameWin64 "dwmapi.dll"))) {
    Write-Error "RE-UE4SS (dwmapi.dll) not found in: $GameWin64"
    exit 1
}

if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stage, (Join-Path $proj "release") | Out-Null

# Copy UE4SS + mod (excluding logs, caches, dumps)
Copy-Item (Join-Path $GameWin64 "dwmapi.dll") "$stage\" -Force
Copy-Item (Join-Path $GameWin64 "ue4ss") "$stage\ue4ss" -Recurse -Force
Get-ChildItem "$stage\ue4ss" -Recurse -Include "*.log", "inspect.log", "*.cache", "*.dmp" | Remove-Item -Force -ErrorAction SilentlyContinue
Copy-Item (Join-Path $proj "README.md") "$stage\README.md" -Force
Copy-Item (Join-Path $proj "README.tr.md") "$stage\README.tr.md" -Force
Copy-Item (Join-Path $proj "LICENSE") "$stage\LICENSE" -Force

if (Test-Path $zipOut) { Remove-Item $zipOut -Force }
Compress-Archive -Path "$stage\*" -DestinationPath $zipOut -Force
Remove-Item $stage -Recurse -Force

Get-Item $zipOut | Select-Object FullName, Length
