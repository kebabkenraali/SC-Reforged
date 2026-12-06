# Strike Commander Reforged - rakenna kaksi erillista buildia.
# (ASCII only: PS 5.1 reads a BOM-less .ps1 as ANSI.)
#
#   .\Rakenna_Buildit.ps1
#
#   dist\flat  - OpenXR on poistettu kokonaan: ei "OpenXR is requested" -ikkunaa.
#   dist\vr    - OpenXR kaytossa ja peli kaynnistyy suoraan VR-tilassa.
#
# Molemmat kaysittaa samaa tools\godot\Godot...exeä: export templateja ei ole
# asennettu, joten tymme project-pohjaiset buildit (oma project.godot + startti).

param([switch]$Aja)

$ErrorActionPreference = "Stop"
$juuri = Split-Path -Parent $MyInvocation.MyCommand.Path
$godot = Join-Path $juuri "tools\godot\Godot_v4.7.2-stable_win64.exe"
$source = Join-Path $juuri "game"
$dist = Join-Path $juuri "dist"

if (-not (Test-Path $godot)) { throw "Godotia ei loydy: $godot" }
if (-not (Test-Path $source)) { throw "Lahdekansiota ei loydy: $source" }

$pois = @(".godot", "models")   # local-only external models are never packaged

function Patch-Project([string]$polku, [switch]$VR) {
	$txt = Get-Content $polku -Raw
	if ($VR) {
		# VR build: OpenXR enabled by project settings, auto-start in VR.
		$txt = $txt -replace '(?m)^openxr/enabled=false$', 'openxr/enabled=true'
		if ($txt -notmatch '(?m)^\[game\]$') {
			$txt = $txt.TrimEnd() + "`r`n`r`n[game]`r`nvr_build=true`r`n"
		}
	} else {
		# Flat build: drop the entire [xr] section. The engine never asks for
		# OpenXR, so no HMD alert can appear on a desktop-only machine.
		$txt = [regex]::Replace($txt, '(?ms)^\[xr\].*?(?=^\[)', '')
	}
	Set-Content -Path $polku -Value $txt -Encoding ASCII
}

foreach ($mode in @("flat", "vr")) {
	$kohde = Join-Path $dist $mode
	if (Test-Path $kohde) { Remove-Item $kohde -Recurse -Force }
	New-Item -ItemType Directory -Force -Path $kohde | Out-Null
	Get-ChildItem $source -Force | Where-Object { $pois -notcontains $_.Name } |
		Copy-Item -Destination $kohde -Recurse -Force
	$proj = Join-Path $kohde "project.godot"
	if (-not (Test-Path $proj)) { throw "project.godot puuttuu: $proj" }
	Patch-Project $proj -VR:($mode -eq "vr")
	if ($mode -eq "flat") {
		Remove-Item (Join-Path $kohde "openxr_action_map.tres") -ErrorAction SilentlyContinue
	}
	Write-Host "BUILD $mode -> $kohde"
}

# Launchers for the project-based flat and VR builds.
$flatBat = @"
@echo off
rem FLAT build: no OpenXR project setting, no HMD needed.
set "DIRARG="
if defined SC_GAME_DIR set DIRARG=--dir="%SC_GAME_DIR%"
"%~dp0tools\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0dist\flat" %DIRARG% %*
"@
$vrBat = @"
@echo off
rem VR build: OpenXR enabled in project.godot, starts in VR automatically.
rem Needs a connected headset/runtime; without one the game falls back to flat.
set "DIRARG="
if defined SC_GAME_DIR set DIRARG=--dir="%SC_GAME_DIR%"
"%~dp0tools\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0dist\vr" %DIRARG% %*
"@
Set-Content -Path (Join-Path $juuri "Kaynnista_Flat_Build.bat") -Value $flatBat -Encoding ASCII
Set-Content -Path (Join-Path $juuri "Kaynnista_VR_Build.bat") -Value $vrBat -Encoding ASCII
Write-Host "LAUNCHERS Kaynnista_Flat_Build.bat / Kaynnista_VR_Build.bat"

if ($Aja) {
	& (Join-Path $juuri "Kaynnista_Flat_Build.bat")
}
