@echo off
title Kaynnista - Cockpit Photo Verification
cd /d "C:/AI_Projektit/strike commander"

echo.
echo ============================================
echo Kaynnista Godot 4 - Cockpit Photo Verification
echo ============================================
echo.
echo Starting Godot with --cockpit=photo flag...
echo.
echo Camera mode can be cycled with 'C' key during gameplay:
echo   0 = Chase view
echo   1 = Cockpit view (F-16 textured photo cockpit)
echo   2 = No cockpit view
echo   3 = Free orbit view
echo.
echo Press C to change camera mode during flight.
echo.
echo ============================================

:: Launch Godot with cockpit=photo parameter
:: --cockpit=photo: flat F-16 photo cockpit instead of original 3D pit
:: --cam=1: valitsee istuinnäkymän
:: --no_enemies --god: test liput (poista tarpeettomat testiliput)
.\Godot_v4.7.2-stable_win64.exe --path game --cockpit=photo --cam=1 --no_enemies --god 2>&1

echo.
echo Godot on suljettu.
echo ============================================
pause