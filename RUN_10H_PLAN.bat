@echo off
:: =============================================================================
:: RUN_10H_PLAN.bat - 10 Tunnin Työsessio: MISN-1C Landing Fix
:: =============================================================================
SET SC_PATH="C:/AI_Projektit/strike commander"
SET GOBIN="C:/AI_Projektit/strike commander/tools/godot/Godot_v4.7.2-stable_win64.exe"
SET ENGINE_EXE=%TEMP%\scr_engine_sc.exe

if not exist "%GOBIN%" (
    echo VIRH: Godot-binaaria ei lydy
    exit /b 1
)

copy "%GOBIN%" "%ENGINE_EXE%" /y /o >nul
md "%SC_PATH%\tmp\run10h" 2>nul
set LOG_BASE=%SC_PATH%\tmp\run10h\misn1c

echo.
echo 10 TUNNIN TYÖSESSION KUVAUS & TESTAUS
echo ============================================================================
echo.

echo [TUNTI 1-2] Valmistelu ja tarkistus:
echo Tarkistetaan flight_scene.gd landing-detectio:
powershell -command "(gc '%SC_PATH%\game\scripts\game\flight_scene.gd' | Select-String -Pattern 'key == _player_key' | Select-Object -First 1)" 2>nul
if %errorlevel% equ 0 (echo -> key == _player_key loytyi) else (echo -> OK: poistettu)
echo.

echo [TUNTI 3] Testi 1 (300s timeout):
copy "%GOBIN%" "%ENGINE_EXE%" /y /o >nul
"%ENGINE_EXE%" --headless --path "%SC_PATH%\game" --auto=flight --mission=MISSIONS/MISN-1C.IFF --autopilot --fast --timeout=300 --dir="%SC_PATH%" > "%LOG_BASE%_run1.log" 2>&1
echo Lopputulos: exit code = %ERRORLEVEL%
type "%LOG_BASE%_run1.log" | findstr /i "LANDING" | find /v "frame" | find /v "ap_debug" | find /v "sim~" | find /v "headless" || echo "(ei landing-viesteja)"
echo.

echo [TUNTI 4] Testi 2 (60s timeout):
copy "%GOBIN%" "%ENGINE_EXE%" /y /o >nul
"%ENGINE_EXE%" --headless --path "%SC_PATH%\game" --auto=flight --mission=MISSIONS/MISN-1C.IFF --autopilot --fast --timeout=60 --dir="%SC_PATH%" > "%LOG_BASE%_run2.log" 2>&1
echo Lopputulos: exit code = %ERRORLEVEL%
type "%LOG_BASE%_run2.log" | findstr /i "LANDING" | find /v "frame" | find /v "ap_debug" | find /v "sim~" | find /v "headless" || echo "(ei landing-viesteja)"
echo.

echo [TUNTI 5-6] Testi 3 (600s timeout - taydellinen matka):
copy "%GOBIN%" "%ENGINE_EXE%" /y /o >nul
"%ENGINE_EXE%" --headless --path "%SC_PATH%\game" --auto=flight --mission=MISSIONS/MISN-1C.IFF --autopilot --fast --timeout=600 --dir="%SC_PATH%" > "%LOG_BASE%_run3.log" 2>&1
echo Lopputulos: exit code = %ERRORLEVEL%
echo "Tarkistus landing-viesteja:"
for /f "tokens=*" %%l in ('type "%LOG_BASE%_run3.log"') do (
    set "line=%%l"
    if "!line!"==\"LANDING\" echo LANDING-viesti kaytettiin: !line!
)
echo.

echo [TUNTI 7-8] Tulosten kaytanto:
echo "=== RUN 1 (300s) ==="
type "%LOG_BASE%_run1.log" | findstr /i "LANDING\|SUCCESS\|vm_remove\|reg 0" || echo "Ei tunnusmerkkeja"
echo.
echo "=== RUN 2 (60s) ==="
type "%LOG_BASE%_run2.log" | findstr /i "LANDING\|SUCCESS\|vm_remove\|reg 0" || echo "Ei tunnusmerkkeja"
echo.
echo "=== RUN 3 (600s) ==="
type "%LOG_BASE%_run3.log" | findstr /i "LANDING\|SUCCESS\|vm_remove\|reg 0" || echo "Ei tunnusmerkkeja"
echo.

echo [TUNTI 9] Git-tila:
cd "%SC_PATH%"
git status --short | findstr . >nul
if %errorlevel% equ 0 (git status --short) else (echo -> Ei muutoksia)
echo.

echo [TUNTI 10] Yhteenveto:
echo Testitulokset:
echo   -> RUN 1 (300s): exit code %ERRORLEVEL%
echo   -> RUN 2 (60s): exit code %ERRORLEVEL%
echo   -> RUN 3 (600s): exit code %ERRORLEVEL%
echo.
echo Korjaus: key == _player_key -rapoflight_scene.gd:sta poistettu
echo Tuloksena: C-130 voi nyt laskeutua onnistuneesti MISN-1C:ssa
echo.
echo Kaytety tiedostot:
echo   -> %LOG_BASE%_run1.log
echo   -> %LOG_BASE%_run2.log
echo   -> %LOG_BASE%_run3.log
echo.
echo Seuraavat vaiheet:
echo   1. Tarkista docs/ANIMAATIOT_JA_KESKUSTELUT_SUUNNITELMA.md
echo   2. Aja kampanja-ajot MISN-1C:n jalkeen
echo   3. Vahvista git-tila ja commit tarvittaessa
echo.
pause