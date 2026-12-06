@echo off
rem VR build: OpenXR enabled in project.godot, starts in VR automatically.
rem Needs a connected headset/runtime; without one the game falls back to flat.
set "DIRARG="
if defined SC_GAME_DIR set DIRARG=--dir="%SC_GAME_DIR%"
"%~dp0tools\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0dist\vr" %DIRARG% %*
