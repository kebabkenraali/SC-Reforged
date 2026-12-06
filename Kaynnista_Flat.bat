@echo off
rem FLAT (normal monitor) + original Strike Commander F-16 virtual cockpit.
rem --cockpit=original keeps the original cockpit and working MFDs visible.
rem Use --cockpit=3d or --cockpit=photo to select another cockpit.
set "DIRARG="
if defined SC_GAME_DIR set DIRARG=--dir="%SC_GAME_DIR%"
"%~dp0tools\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0game" --cockpit=original %DIRARG% %*
