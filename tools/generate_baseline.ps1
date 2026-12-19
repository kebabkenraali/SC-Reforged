# Generate baseline images via visual_sweep
# Käyttö: .\tools\generate_baseline.ps1 [--data "C:/AI_Projektit/SC-REFORGED"]
param(
	[string]$Data = ""
)

$game = 'C:\AI_Projektit\strike commander\game'
$godot = 'C:\AI_Projektit\strike commander\tools\godot\Godot_v4.7.2-stable_win64.exe'
$baseline = 'C:\AI_Projektit\strike commander\tmp\baseline'
$out = Join-Path $baseline 'images'

# Luo kansio
New-Item -ItemType Directory -Force -Path $out | Out-Null

# Kutsu visual_sweep:llä --out=$out --demo (eli --demo lippu)
$godotArgs = "--headless", "--path", $game, "--script", "res://tests/visual_sweep.gd", "--", "--out=$out", "--demo"
if ($Data) { $godotArgs += "--dir=$Data" }

Write-Host "Generating baseline images to $out"
& $godot $godotArgs
Write-Host "Baseline generation done"