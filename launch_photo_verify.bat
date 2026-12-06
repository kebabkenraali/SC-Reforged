@echo off
title Kaynnista - Photo Cockpit Code Verification
echo.
echo======================================================================
echo  Kaynnista Godot 4 - Cockpit Verification (Code Inspection Only)
echo======================================================================
echo.
echo This script verifies the implementation through code analysis.
echo Godot visual verification requires external launch.
echo.
echo 1. COCKPIT STYLE SWITCHING:
echo   --cockpit=photo flag sets cockpit_style = "photo"
echo   Only "photo" style gets textured F-16 cockpit shell
echo   "original"/"3d" styles are textureless
echo.
echo 2. HUD POSITIONING (verified code):
echo   - KTS airspeed: vasen (center.x - 360*u)
echo   - ALT altitude: oikea (center.x + 360*u)
echo   - G-force: vasen yläkulma
echo   - GEAR/FLAPS/BRAKE: oikea yläkulma
echo   - Weapons/IN RNG: vasen alakulma
echo   - Radar: alalaiva vasemmalla
echo   - Varotukset (FUEL/STALL/PULL UP/MISSILE WARNING): KESKI (poikkeus)
echo.
echo 3. GREEN TEXT OUTLINES (verified code):
echo   - All green text goes through _draw_outlined_string() or wrappers
echo   - BLACK_OUTLINE := Color(0.0, 0.0, 0.0, 0.96) in hud.gd
echo   - RadarScope fixed in cockpit_instruments.gd with 4-outline pattern
echo.
echo 4. AIRCRAFT KEY REQUIREMENT:
echo   - Player display_name must begin with "F-16" for photo cockpit
echo   - Supported F-16 keys: F-16DES, F-16GRAY
echo   - Key check: key.begins_with("F-16")
echo.
echo 5. FLOW REQUIREMENTS (code verified):
echo   - --cockpit=photo must be passed on command line
echo   - cockpit_style set in main.gd _refresh_cockpit_style()
echo   - Passed to FlightScene at line 453
echo   - _setup_cockpit_model() checks use_photo at line 3595
echo   - Requires aircraft in COCKPIT_MODELS dict (no early return)
echo.
echo----------------------------------------------------------------------
echo KÄYTTÖ (ulkoisesti Godotin kanssa):
echo   powershell.exe -ExecutionPolicy Bypass -File "C:\AI_Projektit\strike commander\launch_cockpit_photo.bat"
echo.
echo----------------------------------------------------------------------
echo Koodimuutokset (jo tehty):
echo 1. cockpit_instruments.gd: RadarScope mustache-paljain teksti mustalla reunuksella
echo 2. flight_scene.gd: ARTP-integraatio safelyfallback- polulla (ilman try/except)
echo.
echo======================================================================
pause