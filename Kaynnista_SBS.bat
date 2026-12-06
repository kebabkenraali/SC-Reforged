@echo off
rem Strike Commander Reforged - SBS (side-by-side) VR versio.
rem Kaikki renderoidaan stereona; 2D-valikot ja leikkaukset naytetaan
rem suurella maailmaan kiinnitetylla paneelilla, jonka ympari voi katsoa
rem istuen paikan paalla (paan seuranta).
rem Kayttaa paikallista OpenXR Simulatoria, jos se on asennettu (ilman VR-laseja).
rem Aidoilla laseilla kayta: Kaynnista_VR.bat --sbs
rem VR build required: run Rakenna_Buildit.ps1 before launching.
if not exist "%~dp0dist\vr\project.godot" (
	echo VR build missing. Run Rakenna_Buildit.ps1 first.
	exit /b 1
)
set "SIM_RUNTIME=%~dp0arkisto\vr\xr-simulator\openxr_simulator.json"
if exist "%SIM_RUNTIME%" (
	set "XR_RUNTIME_JSON=%SIM_RUNTIME%"
) else (
	echo OpenXR Simulator not installed at arkisto\vr\xr-simulator.
	echo Continuing with the current system OpenXR runtime; without one, VR will fall back to desktop.
)
set "DIRARG="
if defined SC_GAME_DIR set DIRARG=--dir="%SC_GAME_DIR%"
"%~dp0tools\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0dist\vr" --sbs %DIRARG% %*
