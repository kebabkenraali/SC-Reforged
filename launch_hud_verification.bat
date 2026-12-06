@echo off
title Kaynnista - HUD Verification
cd /d "C:/AI_Projektit/strike commander"

echo.
echo ============================================
echo Kaynnista Godot 4 - HUD Verification
echo ============================================
echo.
echo This verification checks:
echo 1. Green text with black outline (_draw_outlined_string)
echo 2. HUD element positioning (off-center except warnings)
echo 3. Readout box positioning
echo.
echo Starting Godot with --cockpit=photo for HUD verification...
echo.
echo During gameplay, observe:
echo - KTS airspeed tape: vasen puoli (vasemmalla)
echo - ALT altitude tape: oikea puoli (oikealla)
echo - G-force: vasen yläkulma
echo - GEAR/FLAPS/BRAKE: oikea yläkulma
echo - Weapons/IN RNG: vasen alakulma
echo - Radar: alalaiva vasemmalla
echo - Varotukset (FUEL/STALL/PULL UP/MISSILE WARNING): keskellä (poikkeus)
echo.
echo Press F1 for help/inventory during flight.
echo.
echo ============================================

:: Launch Godot with cockpit=photo for HUD verification
.\Godot_v4.7.2-stable_win64.exe --path game --cockpit=photo --cam=1 --no_enemies --god 2>&1

echo.
echo Godot on suljettu.
echo ============================================
pause