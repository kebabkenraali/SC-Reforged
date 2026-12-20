# Strike Commander Reforged - koko testisarja yhdella komennolla.
# (tiedosto pysyy ASCII:na - PS 5.1 lukee BOMattoman .ps1:n ANSI:na)
#
#   .\Aja_Testit.ps1                 yksikkotestit + loppulahestyminen + 3 taytta MISN-1A-lentoa
#   .\Aja_Testit.ps1 -Taydet 5       sama, 5 taytta lentoa (M1:n hyvaksymisraja)
#   .\Aja_Testit.ps1 -Taydet 0       vain yksikkotestit + loppulahestyminen (alle minuutti)
#   .\Aja_Testit.ps1 -Hitaat         lisaksi all_missions_test (useita minuutteja)
#   .\Aja_Testit.ps1 -CampaignSweep  headless MID1-demo campaign through stage 5 (slow)
#   .\Aja_Testit.ps1 -Only flight_test,mission_test   only selected unit tests
#   .\Aja_Testit.ps1 -ApproachOnly   only the landing approach workload
#   .\Aja_Testit.ps1 -Data "C:/Gog games/Strike Commander"
#   $env:SC_TEST_TEMP / $env:SC_TEST_LOGS  oma moottorikopio ja lokit (eristys)
#
# Pelidata: -Data, muuten ymparistomuuttuja SC_GAME_DIR, muuten pelin oma
# automaattihaku (asetuksiin tallennettu kansio).
# Lokit: tmp\testit\ (ei versionhallinnassa). Paluukoodi = epaonnistuneiden kohtien maara.
#
# Moottorista tehdaan oma nimikopio temp-kansioon, jotta tama skripti ei koskaan
# osu muiden istuntojen Godot-prosesseihin. Ala kayta Stop-Process -Name Godot*.

param(
	[int]$Taydet = 3,
	[switch]$Hitaat,
	[string]$Data = $env:SC_GAME_DIR,
	[string[]]$Only,
	[switch]$ApproachOnly,
	[switch]$CampaignSweep
)

$ErrorActionPreference = "Stop"
$juuri  = Split-Path -Parent $MyInvocation.MyCommand.Path
$lahde  = Join-Path $juuri "tools\godot\Godot_v4.7.2-stable_win64.exe"
$game   = (Join-Path $juuri "game") -replace '\\', '/'
# Isolation: each session gets its own engine copy and log directory when
# SC_TEST_TEMP / SC_TEST_LOGS are set (or from OPENCODE_SESSION_ID by default).
# Other sessions' clicks or engine copies cannot reach these runs.
$sessio = $env:OPENCODE_SESSION_ID
if (-not $sessio) { $sessio = "pid$PID" }
$sessio = ($sessio -replace '[^A-Za-z0-9_-]', '_')
$lokit  = if ($env:SC_TEST_LOGS) { $env:SC_TEST_LOGS } else { Join-Path $juuri "tmp\testit" }
$temp   = if ($env:SC_TEST_TEMP) { $env:SC_TEST_TEMP } else { Join-Path $env:TEMP ("sc_reforged_" + $sessio) }
$engine = Join-Path $temp "scr_engine_testit.exe"

if (-not (Test-Path $lahde)) { Write-Host "Moottoria ei loydy: $lahde"; exit 99 }
New-Item -ItemType Directory -Force -Path $lokit, $temp | Out-Null
if (-not (Test-Path $engine) -or (Get-Item $engine).Length -ne (Get-Item $lahde).Length) {
	Copy-Item $lahde $engine -Force
}

$tulokset = New-Object System.Collections.ArrayList
$viat = 0

function Kaynnista([string]$nimi, [string[]]$argit) {
	$kaikki = @('--headless', '--path', "`"$game`"") + $argit
	$p = Start-Process -FilePath $engine -ArgumentList $kaikki -PassThru -WindowStyle Hidden `
		-RedirectStandardOutput (Join-Path $lokit "$nimi.out") `
		-RedirectStandardError (Join-Path $lokit "$nimi.err")
	# PS 5.1: the exit code is only kept when the handle is opened at start.
	$null = $p.Handle
	return $p
}

function Odota($p, [int]$sekunnit) {
	if (-not $p.WaitForExit($sekunnit * 1000)) {
		Stop-Process -Id $p.Id -Force
		return "JUMI"
	}
	return [string]$p.ExitCode
}

function Skriptivirheet([string]$nimi) {
	$rivit = @(Get-Content (Join-Path $lokit "$nimi.err") -ErrorAction SilentlyContinue |
		Where-Object { $_ -match 'SCRIPT ERROR|Parse Error' })
	return $rivit.Count
}

function Kirjaa([string]$nimi, [bool]$ok, [string]$tieto) {
	$tila = "OK  "
	if (-not $ok) { $tila = "VIKA"; $script:viat++ }
	[void]$tulokset.Add(("{0}  {1,-22} {2}" -f $tila, $nimi, $tieto))
	Write-Host ("{0}  {1,-22} {2}" -f $tila, $nimi, $tieto)
}

function Lentoargit([string[]]$lisa) {
	$a = @('--auto=flight', '--mission=MISSIONS/MISN-1A.IFF', '--fast', '--ap_debug') + $lisa
	if ($Data) { $a += "--dir=`"$Data`"" }
	return $a
}

function Lentotulos([string]$nimi) {
	$ulos = @(Get-Content (Join-Path $lokit "$nimi.out") -ErrorAction SilentlyContinue)
	$loppu = $ulos | Where-Object { $_ -match 'MISSION OVER' } | Select-Object -Last 1
	$runko = $ulos | Where-Object { $_ -match '^\s+Hull:' } | Select-Object -Last 1
	if (-not $loppu) { return "ei MISSION OVER -rivia" }
	return (($loppu -replace '^HEADLESS: MISSION OVER ', '') + " |" + $runko).Trim()
}

# --- 1. Yksikkotestit -------------------------------------------------------
Write-Host "== Yksikkotestit =="
$testit = @('smoke_test', 'boot_dispatch_test', 'mission_test', 'waypoint_test', 'conversation_test', 'coverage_test',
	'mission_events_test', 'voice_audit', 'models_test', 'terrain_test', 'tactical_ops_test',
	'mission_index_test',
	'loadout_test', 'economy_test', 'waypoint_approach_test', 'cockpit_test', 'cockpit_windows_test', 'cockpit_instrument_editor_test', 'cockpit_systems_test', 'briefing_screen_test', 'selims_contract_test', 'wingman_radio_test', 'debrief_stats_test', 'archive_robustness_test', 'hud_layout_test', 'artp_decoder_test', 'ckpt_info_test', 'cheats_test', 'vm_test', 'vm_resume_test', 'flight_test', 'landing_guidance_test', 'aircraft_ground_test', 'autopilot_route_priority_test', 'autopilot_spot_route_test', 'autopilot_combat_test', 'autopilot_stall_breakoff_test', 'autopilot_pullup_test', 'override_test',
	'campaign_test', 'campaign_state_test', 'tactical_flow_test', 'story_test', 'cutscene_vm_test', 'audio_test', 'vr_test', 'shader_test', 'camera_view_test', 'cutscene_audio_test', 'hud_attachment_test', 'librealspace_parity_test', 'f16_3d_cockpit_test', 'content_parity_test', 'mission_end_to_end_test', 'mechanic_branch_test', 'prog_ops_test', 'prog_coverage_test', 'gameflow_coverage_test', 'music_test', 'demo_test')
if ($Hitaat) { $testit += 'all_missions_test', 'cockpit_mission_sweep' }
if ($ApproachOnly -and $Only.Count -gt 0) { throw 'Use -ApproachOnly or -Only, not both.' }
if ($ApproachOnly) { $testit = @(); $Taydet = 0 }
if ($Only.Count -gt 0) {
	$unknown = @($Only | Where-Object { $_ -notin $testit })
	if ($unknown.Count -gt 0) { throw "Unknown test name(s): $($unknown -join ', ')" }
	$testit = @($testit | Where-Object { $_ -in $Only })
}
foreach ($t in $testit) {
	$raja = 150
	if ($t -eq 'all_missions_test') { $raja = 900 }
	$testargit = @('--script', "res://tests/$t.gd")
	if ($t -eq 'demo_test') { $testargit += @('--', '--demo') }
	$koodi = Odota (Kaynnista $t $testargit) $raja
	$sv = Skriptivirheet $t
	$vika = @(Get-Content (Join-Path $lokit "$t.out") | Where-Object { $_ -match 'failures=' }) | Select-Object -Last 1
	Kirjaa $t (($koodi -eq "0") -and ($sv -eq 0)) "exit=$koodi skriptivirheita=$sv $vika"
}

if ($Only.Count -eq 0) {
# --- 2. Loppulahestyminen (8 km finaali, noin 10 s) -------------------------
# Tavoitteet ovat tekematta, joten oikea tulos on "incomplete" + "Landed at base", runko ehja.
Write-Host "== Loppulahestyminen =="
$koodi = Odota (Kaynnista 'approach' (Lentoargit @('--approach', '--status=5', '--timeout=150'))) 180
$tulos = Lentotulos 'approach'
Kirjaa 'approach' (($tulos -match 'Landed at base') -and ($tulos -match 'Hull:\s+100') -and ((Skriptivirheet 'approach') -eq 0)) "exit=$koodi $tulos"

# --- 3. Taydet MISN-1A-lennot rinnakkain ------------------------------------
if ($Taydet -gt 0) {
	Write-Host "== Taysi MISN-1A x $Taydet (rinnakkain, muutama minuutti) =="
	$ajot = @()
	for ($i = 1; $i -le $Taydet; $i++) {
		$ajot += , @("m1_$i", (Kaynnista "m1_$i" (Lentoargit @('--autopilot', '--status=30', '--timeout=540'))))
	}
	$onnistui = 0
	foreach ($a in $ajot) {
		$koodi = Odota $a[1] 600
		$ok = ($koodi -eq "0") -and ((Skriptivirheet $a[0]) -eq 0)
		if ($ok) { $onnistui++ }
		Kirjaa $a[0] $ok "exit=$koodi $(Lentotulos $a[0])"
	}
	Write-Host "Taydet lennot: $onnistui / $Taydet onnistui"
}
}

if ($CampaignSweep) {
	# Headless integration test for the campaign flow: a full unattended MID1
	# demo run must pass stage 4 (the autopilot air-chase stall) without the
	# per-flight watchdog having to force a result. Slow: keep it out of the
	# default suite and out of -Hitaat.
	# --ap_fire: the autopilot releases weapons only with this flag (default
	# off since 2026-12-18). Without it the campaign flights circle bandits
	# that cannot be shot down and every flight hits the watchdog (observed
	# 2026-12-20: timeouts at stages 0/1/2/4/6/8).
	Write-Host "== Kampanjasavu: MID1 demo, stage 5 saavutettava =="
	$sweepargit = @('--auto=campaign', '--campaign_auto', '--autopilot', '--demo',
		'--ap_fire', '--fast', '--timeout=1500', '--status=30')
	if ($Data) { $sweepargit += "--dir=`"$Data`"" }
	$koodi = Odota (Kaynnista 'campaign_sweep' $sweepargit) 1560
	$sweepulos = @(Get-Content (Join-Path $lokit "campaign_sweep.out") -ErrorAction SilentlyContinue)
	$vaiheet = @($sweepulos | Where-Object { $_ -match 'CAMPAIGN: enter_stage (\d+)' } |
		ForEach-Object { [int]$Matches[1] })
	$maksi = 0
	if ($vaiheet.Count -gt 0) { $maksi = ($vaiheet | Measure-Object -Maximum).Maximum }
	$jump = @($sweepulos | Where-Object { $_ -match 'CAMPAIGN FLIGHT TIMEOUT stage=4' }).Count
	$valmis = @($sweepulos | Where-Object { $_ -match 'CAMPAIGN COMPLETE' }).Count
	Kirjaa 'campaign_sweep' (($maksi -ge 5) -and ($jump -eq 0) -and ((Skriptivirheet 'campaign_sweep') -eq 0)) `
		"exit=$koodi max_stage=$maksi stage4_watchdog=$jump complete=$valmis"
}

Write-Host ""
Write-Host "== Yhteenveto: $viat vikaa, lokit $lokit =="
exit $viat
