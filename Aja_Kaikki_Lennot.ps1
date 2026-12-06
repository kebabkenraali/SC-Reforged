param(
	[int]$Batch = 12,
	[int]$Timeout = 600,
	[switch]$Missing,
	[switch]$Resume,
	[switch]$ReportOnly,
	[string]$Data = $env:SC_GAME_DIR,
	[string[]]$Mission,
	[switch]$DebugLog,
	[int]$Status = 120,
	[string]$ReportPath = 'tmp\all_flights_results.csv'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$game = Join-Path $root 'game'
$engineSource = Join-Path $root 'tools\godot\Godot_v4.7.2-stable_win64.exe'
$engine = Join-Path $env:TEMP 'scr_engine_testit.exe'
$outDir = Join-Path $root 'tmp\all_flights'
$resultsPath = if ([IO.Path]::IsPathRooted($ReportPath)) { $ReportPath } else { Join-Path $root $ReportPath }
$reportColumns = @(
	'mission_id', 'exit_code', 'timed_out', 'timeout_type', 'startup_completed', 'startup_error',
	'mission_result', 'debrief_missing', 'classification', 'reason', 'simulated_seconds', 'speed_mps',
	'vertical_speed_mps', 'pitch_degrees', 'bank_degrees', 'altitude_m', 'on_ground', 'navigation',
	'autopilot_mode', 'flight_detail', 'autopilot_debug', 'goaround_events', 'landing_history',
	'status_line', 'debrief_line', 'stdout_log', 'stderr_log'
)

if ($ReportOnly) {
	if (-not (Test-Path -LiteralPath $resultsPath -PathType Leaf)) {
		throw "Flight report not found: $resultsPath"
	}
	$reportRows = @(Import-Csv -LiteralPath $resultsPath)
	Write-Host "report=$resultsPath missions=$($reportRows.Count)"
	$reportRows | Group-Object classification | Sort-Object Name |
		ForEach-Object { Write-Host ("{0}={1}" -f $_.Name, $_.Count) }
	$noResultRows = @($reportRows | Where-Object { $_.classification -eq 'NO_RESULT' })
	$noResultRows | Group-Object autopilot_mode | Sort-Object Name |
		ForEach-Object { Write-Host ("NO_RESULT autopilot={0} count={1}" -f $_.Name, $_.Count) }
	$noResultRows | Sort-Object mission_id | ForEach-Object {
		Write-Host ("NO_RESULT {0} exit={1} timeout={2} startup={3} sim={4} nav={5} ap={6} speed={7} bank={8} agl={9}" -f `
			$_.mission_id, $_.exit_code, $_.timeout_type, $_.startup_error, $_.simulated_seconds,
			$_.navigation, $_.autopilot_mode, $_.speed_mps, $_.bank_degrees, $_.altitude_m)
	}
	return
}

if ($Batch -lt 1) { throw 'Batch must be at least 1.' }
if ($Timeout -lt 1) { throw 'Timeout must be at least 1 second.' }
if ($Status -lt 1) { throw 'Status must be at least 1 second.' }
if ($Missing -and $Resume) { throw 'Use either -Missing or -Resume, not both.' }
if ([string]::IsNullOrWhiteSpace($Data)) {
	throw 'Pass the original game install folder with -Data, or set SC_GAME_DIR.'
}
if (-not (Test-Path -LiteralPath $Data -PathType Container)) {
	throw "Game data folder not found: $Data"
}
if (-not (Test-Path -LiteralPath $engineSource -PathType Leaf)) {
	throw "Godot executable not found: $engineSource"
}
if (-not (Test-Path -LiteralPath $engine) -or
		(Get-Item -LiteralPath $engine).Length -ne (Get-Item -LiteralPath $engineSource).Length) {
	Copy-Item -LiteralPath $engineSource -Destination $engine -Force
}

$Data = (Resolve-Path -LiteralPath $Data).Path
$missionDocs = @(Get-ChildItem -LiteralPath (Join-Path $root 'docs\tehtavat') -Filter 'MISN-*.md' -File |
	Sort-Object Name)
if ($missionDocs.Count -eq 0) { throw 'No mission documentation found in docs\tehtavat.' }
$missionIds = @($missionDocs | ForEach-Object { $_.BaseName.ToUpperInvariant() } | Sort-Object -Unique)

if ($Mission.Count -gt 0) {
	$requestedIds = @()
	foreach ($name in $Mission) {
		$id = [IO.Path]::GetFileNameWithoutExtension($name).ToUpperInvariant()
		if ($id -notmatch '^MISN-[A-Z0-9]+$') { throw "Invalid mission ID: $name" }
		if ($id -notin $missionIds) { throw "Mission is not in the documented flight set: $id" }
		$requestedIds += $id
	}
	$missionIds = @($requestedIds | Sort-Object -Unique)
}

$resultsByMission = @{}
$hasPreviousReport = Test-Path -LiteralPath $resultsPath -PathType Leaf
if ($Missing -or $Resume) {
	if ($hasPreviousReport) {
		$previous = @(Import-Csv -LiteralPath $resultsPath)
		foreach ($row in $previous) {
			if (-not [string]::IsNullOrWhiteSpace($row.mission_id)) {
				$resultsByMission[$row.mission_id] = $row
			}
		}
	} elseif ($Resume) {
		throw "Cannot resume without a CSV report: $resultsPath"
	}
}
if ($Missing) {
	if ($hasPreviousReport) {
		$missingIds = @($previous | Where-Object { $_.classification -eq 'NO_RESULT' } |
			ForEach-Object { $_.mission_id })
	} else {
		$legacyPath = Join-Path $root 'tmp\all_flights_results.txt'
		if (-not (Test-Path -LiteralPath $legacyPath -PathType Leaf)) {
			throw "No prior flight report found: $resultsPath"
		}
		$missingIds = @(Get-Content -LiteralPath $legacyPath |
			Where-Object { $_ -match 'NO_RESULT' } |
			ForEach-Object { ($_ -split '\|')[0].ToUpperInvariant() })
	}
	$missionIds = @($missionIds | Where-Object { $_ -in $missingIds })
} elseif ($Resume) {
	$missionIds = @($missionIds | Where-Object { -not $resultsByMission.ContainsKey($_) })
}

if ($missionIds.Count -eq 0) {
	Write-Host 'No missions selected.'
	return
}

New-Item -ItemType Directory -Force -Path $outDir, (Split-Path -Parent $resultsPath) | Out-Null
$game = (Resolve-Path -LiteralPath $game).Path
Write-Host "missions=$($missionIds.Count) batch=$Batch timeout=$Timeout data=$Data"

for ($i = 0; $i -lt $missionIds.Count; $i += $Batch) {
	$end = [Math]::Min($i + $Batch - 1, $missionIds.Count - 1)
	$slice = @($missionIds[$i..$end])
	$procs = @()
	foreach ($id in $slice) {
		$args = @('--headless', '--path', "`"$game`"", '--auto=flight',
			"--mission=MISSIONS/$id.IFF", '--autopilot', '--fast', "--status=$Status",
			"--timeout=$Timeout", "--dir=`"$Data`"")
		if ($DebugLog) { $args += '--log', '--ap_debug' }
		$outPath = Join-Path $outDir "$id.out"
		$errPath = Join-Path $outDir "$id.err"
		try {
			$p = Start-Process -FilePath $engine -ArgumentList $args -PassThru -WindowStyle Hidden `
				-RedirectStandardOutput $outPath -RedirectStandardError $errPath
		} catch {
			$resultsByMission[$id] = [pscustomobject]@{
				mission_id = $id
				exit_code = ''
				timed_out = $false
				timeout_type = 'none'
				startup_completed = $false
				startup_error = $_.Exception.Message
				mission_result = ''
				debrief_missing = $true
				classification = 'NO_RESULT'
				reason = ''
				simulated_seconds = ''
				speed_mps = ''
				vertical_speed_mps = ''
				pitch_degrees = ''
				bank_degrees = ''
				altitude_m = ''
				on_ground = ''
				navigation = ''
				autopilot_mode = ''
				flight_detail = ''
				autopilot_debug = ''
				goaround_events = ''
				landing_history = ''
				status_line = ''
				debrief_line = ''
				stdout_log = "tmp/all_flights/$id.out"
				stderr_log = "tmp/all_flights/$id.err"
			}
			Write-Host "$id startup_error=$($_.Exception.Message)"
			continue
		}
		$null = $p.Handle
		$procs += [pscustomobject]@{ Id = $id; Process = $p; OutPath = $outPath; ErrPath = $errPath }
	}

	foreach ($item in $procs) {
		$processTimedOut = -not $item.Process.WaitForExit(($Timeout + 120) * 1000)
		if ($processTimedOut) {
			try { $item.Process.Kill() } catch [System.InvalidOperationException] { }
			$item.Process.WaitForExit()
		}
		$item.Process.Refresh()
		$exitCode = [string]$item.Process.ExitCode
		$timeoutType = 'none'
		if ($processTimedOut) { $timeoutType = 'process' }
		elseif ($exitCode -eq '4') { $timeoutType = 'engine' }

		$stdout = @(Get-Content -LiteralPath $item.OutPath -ErrorAction SilentlyContinue)
		$debriefLine = $stdout | Where-Object { $_ -match 'HEADLESS: MISSION OVER result=' } | Select-Object -Last 1
		$startupLine = $stdout | Where-Object { $_ -match '^HEADLESS: auto=' } | Select-Object -First 1
	$statusLine = $stdout | Where-Object { $_ -match '^HEADLESS: frame ' } | Select-Object -Last 1
	$flightLog = $stdout | Where-Object { $_ -match '^LOG mode=' } | Select-Object -Last 1
	$apDebugLine = $stdout | Where-Object { $_ -match '^HEADLESS:\s+ap_debug:' } | Select-Object -Last 1
	$goaroundEvents = @($stdout | Where-Object { $_ -match '^HEADLESS:\s+ap_debug:.*ga=true\(' } |
		Select-Object -Last 8) -join ' || '
	$landingHistory = @($stdout | Where-Object { $_ -match '^HEADLESS:\s+ap_debug:\s+land d=' } |
		Select-Object -Last 12) -join ' || '
	$startupCompleted = -not [string]::IsNullOrEmpty($startupLine)
		$startupError = ''
		if (-not $startupCompleted -and $timeoutType -eq 'none') {
			$stderrLine = Get-Content -LiteralPath $item.ErrPath -ErrorAction SilentlyContinue |
				Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -First 1
 		$startupError = if ($stderrLine) { $stderrLine.Trim() } else { 'Flight startup marker was not emitted.' }
 	}
 	$simulatedSeconds = ''
 	$speed = ''
 	$verticalSpeed = ''
 	$pitch = ''
 	$bank = ''
 	$altitude = ''
 	$onGround = ''
 	$navigation = ''
 	$autopilotMode = ''
 	if ($statusLine -match 'sim~(?<sim>\d+)s\s+spd=(?<speed>-?\d+)\s+m/s\s+vy=(?<vy>-?\d+)\s+pitch=(?<pitch>-?\d+)\s+bank=(?<bank>-?\d+)\s+agl=(?<alt>-?\d+)\s+m\s+ground=(?<ground>\w+)\s+nav=(?<nav>\d+/\d+)\s+ap=(?<ap>\S+)') {
 		$simulatedSeconds = $Matches.sim
 		$speed = $Matches.speed
 		$verticalSpeed = $Matches.vy
 		$pitch = $Matches.pitch
 		$bank = $Matches.bank
 		$altitude = $Matches.alt
 		$onGround = $Matches.ground
 		$navigation = $Matches.nav
 		$autopilotMode = $Matches.ap
 	}
 	$autopilotDebug = ''
 	if ($apDebugLine -match '^HEADLESS:\s+ap_debug:\s+(?<debug>.*)$') { $autopilotDebug = $Matches.debug }
 	$missionResult = ''
		$reason = ''
		if ($debriefLine -match 'HEADLESS: MISSION OVER result=(?<result>\S+)\s*(?<reason>.*)$') {
			$missionResult = $Matches.result.ToLowerInvariant()
			$reason = $Matches.reason.Trim()
		}
		$debriefMissing = [string]::IsNullOrEmpty($debriefLine)
		$classification = 'NO_RESULT'
		if (-not $debriefMissing -and $missionResult -in @('success', 'incomplete', 'failed')) {
			$classification = $missionResult
		}

		$resultsByMission[$item.Id] = [pscustomobject]@{
			mission_id = $item.Id
			exit_code = $exitCode
			timed_out = ($timeoutType -ne 'none')
			timeout_type = $timeoutType
			startup_completed = $startupCompleted
			startup_error = $startupError
			mission_result = $missionResult
			debrief_missing = $debriefMissing
			classification = $classification
			reason = $reason
			simulated_seconds = $simulatedSeconds
			speed_mps = $speed
			vertical_speed_mps = $verticalSpeed
			pitch_degrees = $pitch
			bank_degrees = $bank
			altitude_m = $altitude
			on_ground = $onGround
			navigation = $navigation
			autopilot_mode = $autopilotMode
			flight_detail = [string]$flightLog
			autopilot_debug = $autopilotDebug
			goaround_events = $goaroundEvents
			landing_history = $landingHistory
			status_line = [string]$statusLine
			debrief_line = [string]$debriefLine
			stdout_log = "tmp/all_flights/$($item.Id).out"
			stderr_log = "tmp/all_flights/$($item.Id).err"
		}
		Write-Host ("{0} exit={1} timeout={2} debrief_missing={3} result={4} reason={5} sim={6} nav={7} ap={8} speed={9}" -f `
			$item.Id, $exitCode, $timeoutType, $debriefMissing, $classification,
			$reason, $simulatedSeconds, $navigation, $autopilotMode, $speed)
	}
	$reportRows = @($resultsByMission.Values | Sort-Object mission_id)
	$reportRows | Select-Object -Property $reportColumns | Export-Csv -LiteralPath $resultsPath -NoTypeInformation -Encoding UTF8
	Write-Host "batch done: report has $($reportRows.Count)/$($missionDocs.Count) missions"
}

Write-Host "report=$resultsPath"
$reportRows | Group-Object classification | Sort-Object Name |
	ForEach-Object { Write-Host ("{0}={1}" -f $_.Name, $_.Count) }
$noResultRows = @($reportRows | Where-Object { $_.classification -eq 'NO_RESULT' })
$noResultRows | Group-Object autopilot_mode | Sort-Object Name |
	ForEach-Object { Write-Host ("NO_RESULT autopilot={0} count={1}" -f $_.Name, $_.Count) }
$noResultRows | Sort-Object mission_id | ForEach-Object {
	Write-Host ("NO_RESULT {0} sim={1} nav={2} ap={3} speed={4} bank={5} agl={6}" -f `
		$_.mission_id, $_.simulated_seconds, $_.navigation, $_.autopilot_mode, $_.speed_mps, $_.bank_degrees, $_.altitude_m)
}
if ($DebugLog) {
	$reportRows | Where-Object { $_.mission_id -in $missionIds } | Sort-Object mission_id | ForEach-Object {
		Write-Host ("FLIGHT_DETAIL {0}: {1}" -f $_.mission_id, $_.flight_detail)
		Write-Host ("AUTOPILOT_DEBUG {0}: {1}" -f $_.mission_id, $_.autopilot_debug)
		Write-Host ("GOAROUND_EVENTS {0}: {1}" -f $_.mission_id, $_.goaround_events)
		Write-Host ("LANDING_HISTORY {0}: {1}" -f $_.mission_id, $_.landing_history)
	}
}
