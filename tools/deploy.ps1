param(
    [string]$GameWin64 = "C:\Program Files (x86)\Steam\steamapps\common\ContractVille\ContractVille\Binaries\Win64"
)

$proj = Split-Path -Parent $PSScriptRoot
$src = Join-Path $proj "src"
$dest = Join-Path $GameWin64 "ue4ss\Mods\ContractVille10Players"
$modsTxt = Join-Path $GameWin64 "ue4ss\Mods\mods.txt"

if (-not (Test-Path (Join-Path $GameWin64 "ue4ss"))) {
    Write-Error "UE4SS not found in: $GameWin64. Please extract RE-UE4SS there first."
    exit 1
}

New-Item -ItemType Directory -Force -Path "$dest\Scripts" | Out-Null
Copy-Item -Path "$src\Scripts\*" -Destination "$dest\Scripts\" -Recurse -Force
New-Item -ItemType File -Force -Path "$dest\enabled.txt" | Out-Null

# Ensure ContractVille10Players : 1 is in mods.txt
if (Test-Path $modsTxt) {
    $content = Get-Content $modsTxt -Raw
    if ($content -notmatch "ContractVille10Players") {
        $content = "ContractVille10Players : 1`r`n" + $content
        Set-Content -Path $modsTxt -Value $content -NoNewline
    }
}

Write-Output "Deployed ContractVille10Players mod to: $dest"
