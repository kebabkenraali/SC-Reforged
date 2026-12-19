# Oracle-kävelijä: ajaa tehtäviä N kertaa, kerää spawns.json-artefaktit,
# vertaa baselineen tai tallentaa ensimmäisen baselineen.
# Yhden tehtävän epäonnistuminen ei pysäytä ajoa; yhteenveto kirjoitetaan
# tmp\oracle\walk_summary.json-tiedostoon.
# Käyttö: .\tools\oracle_walk.ps1 [-Missions "MISN-1A","MISN-1C"] [-Repeats 2] [-Data "..."] [-Seed ""]
param(
    [string]$Missions = "MISN-1A,MISN-1C",
    [int]$Repeats = 2,
    [string]$Data = "C:/AI_Projektit/SC-REFORGED",
    [string]$Seed = ""
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$eng = Get-ChildItem (Join-Path $root "tools\godot") -Filter "Godot*.exe" -Recurse | Select-Object -First 1
$logs = Join-Path $root "tmp\testit"
$oracle = Join-Path $root "tmp\oracle"
New-Item -ItemType Directory -Force -Path $logs, $oracle | Out-Null
$summary = [ordered]@{}
# -File-kutsussa taulukko latistuu yhdeksi merkkijonoksi: pilkotaan se tässä.
$missionNames = $Missions -split "[,;\s]+" | Where-Object { $_ -ne "" }

foreach ($m in $missionNames) {
    $status = "?"
    try {
        $dir = Join-Path $oracle $m
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $okRuns = 0
        for ($r = 1; $r -le $Repeats; $r++) {
            $log = Join-Path $logs "walk_${m}_$r.out"
            $errf = Join-Path $logs "walk_${m}_$r.err"
            $argStr = '--headless --path "' + (Join-Path $root "game") + '" --auto=flight --mission=MISSIONS/' + $m + '.IFF --autopilot --god --log --fast --timeout=400 --dir=' + $Data
            if ($Seed -ne "") { $argStr += " --seed=$Seed" }
            $p = Start-Process -FilePath $eng.FullName -ArgumentList $argStr -PassThru -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError $errf
            $null = $p.Handle
            $null = $p.WaitForExit(1500000)
            $spawnOut = Join-Path $dir "spawns.json"
            python (Join-Path $root "tools\oracle_artifacts.py") spawns $log --out $spawnOut
            if (Test-Path $spawnOut) {
                Copy-Item $spawnOut (Join-Path $dir "run_$r.json") -Force
                $okRuns++
            }
            Write-Host "  $m toisto $r valmis"
        }
        $baseline = Join-Path $root "oracle_baselines\$m"
        if ($okRuns -eq 0) {
            $status = "NO_RUNS"
        } elseif (Test-Path $baseline) {
            $cmp = python (Join-Path $root "tools\compare_oracle.py") --baseline $baseline --candidate $dir
            if ($LASTEXITCODE -eq 0) { $status = "PASS" } else { $status = "FAIL" }
            $cmp | Select-Object -Last 3 | ForEach-Object { Write-Host "  $_" }
        } else {
            New-Item -ItemType Directory -Force -Path $baseline | Out-Null
            Copy-Item (Join-Path $dir "spawns.json") (Join-Path $baseline "spawns.json") -Force
            $status = "BASELINE"
            Write-Host "  baseline tallennettu: $m"
        }
    } catch {
        $status = "ERROR"
        Write-Host "  $m EPAONNISTUI: $_"
    }
    $summary[$m] = $status
}

$summary | ConvertTo-Json | Set-Content (Join-Path $oracle "walk_summary.json") -Encoding UTF8
Write-Host "--- yhteenveto ($($summary.Count) tehtävää) ---"
$summary.GetEnumerator() | ForEach-Object { Write-Host ("  {0}: {1}" -f $_.Key, $_.Value) }
