@echo off
rem FLAT build: no OpenXR project setting, no HMD needed.
rem Start with the original F-16 cockpit; command-line args may override it.
set "DIRARG="
if defined SC_GAME_DIR set DIRARG=--dir="%SC_GAME_DIR%"
"%~dp0tools\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0dist\flat" --cockpit=original %DIRARG% %*
