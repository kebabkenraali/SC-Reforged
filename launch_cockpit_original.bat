@echo off
title Kaynnista - Original F-16 Cockpit Verification
cd /d "%~dp0"

echo.
echo ============================================
echo Kaynnista Godot 4 - Original F-16 Cockpit Verification
echo ============================================
echo.
echo Starting Godot with the original 3D cockpit and working MFDs...
echo.
echo Camera mode can be cycled with 'C' key during gameplay:
echo   0 = Chase view
echo   1 = Cockpit view (original 3D pit)
echo   2 = No cockpit view
echo   3 = Free orbit view
echo.
echo Press C to change camera mode during flight.
echo.
echo ============================================

:: Launch Godot with the original F-16 cockpit explicitly selected.
:: --cam=1: valitsee istuinnäkymän
:: --no_enemies --god: test liput
.\tools\godot\Godot_v4.7.2-stable_win64.exe --path "%~dp0game" --cockpit=original --cam=1 --no_enemies --god %*

echo.
echo Godot on suljettu.
echo ============================================
pause