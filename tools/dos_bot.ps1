# DOS-botti V1: puoliautomaattinen dokumentaatioajo alkuperaiselle pelille.
#
# Edellyttaa: DOSBox-X kaynnissa (MCP serve portissa 5151) ja peli LENTOTILASSA
# (otsikko STRIKE). Valikko on hiiriohjattu, joten tehtavaan siirtyminen tehdaan
# kayttajan toimesta; tasta eteenpain ajo on automatisoitu.
#
# Tekee: lahettaa A:n (autopilotti), kaappaa N ruutua valein:
#   BREAK -> GDT 0x48 base A0000 -> MEMDUMPBIN 48:0 -> palautus -> DAC-paletti -> RUN
# Tallentaa joka kuvasta VRAM-dumpin, paletin, renderoidyn PNG:n ja manifest.json.
#
# Kaytto: .\tools\dos_bot.ps1 [-Shots 10] [-IntervalSec 5] [-OutDir ...]
param(
    [int]$Shots = 10,
    [int]$IntervalSec = 5,
    [string]$OutDir = ""
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$dbx = Join-Path $root "tmp\dbx"
$q = Join-Path $dbx "queue"
$dump = Join-Path $env:TEMP "opencode\dbxoracle"
New-Item -ItemType Directory -Force -Path $dump | Out-Null
if ($OutDir -eq "") { $OutDir = Join-Path $dbx ("bot_run_" + (Get-Date -Format "yyyyMMdd_HHmmss")) }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$pidDosbox = [int](Get-Content (Join-Path $dbx "dosbox.pid"))
$proc = Get-Process -Id $pidDosbox -ErrorAction SilentlyContinue
if (-not $proc) { throw "DOSBox-X ei ole kaynnissa - kaynnista se ensin." }
if ($proc.MainWindowTitle -notmatch "STRIKE") {
    throw "Peli ei ole lentotilassa (otsikko: $($proc.MainWindowTitle)). Lennä tehtävään ensin (valikko on hiiriohjattu)."
}

$manifest = @()
python (Join-Path $dbx "tools\sendkeys_force.py") "a" | Out-Null
for ($i = 1; $i -le $Shots; $i++) {
    $name = "bot_shot_{0:D3}" -f $i
    $bin = Join-Path $dump "$name.bin"
    @"
BREAK
EXEC SM 18:1448 FF FF 00 00 0A 92 00 00
EXEC MEMDUMPBIN 48:0 10000 $bin
EXEC SM 18:1448 FF FF 00 80 0B 92 00 00
EXEC OUTP 3C7 00
REPEAT 768 EXEC INP 3C9
EXEC RUN
"@ | Set-Content (Join-Path $q "$name.cmd") -Encoding ASCII
    $done = $false
    for ($w = 0; $w -lt 40; $w++) {
        if (Test-Path (Join-Path $q "$name.out")) { $done = $true; break }
        Start-Sleep -Seconds 2
    }
    if (-not $done) { Write-Warning "kaappaus $i aikakatkaisi - lopetetaan"; break }
    $pal = Join-Path $OutDir "$name.pal.txt"
    Copy-Item (Join-Path $q "$name.out") $pal -Force
    Copy-Item $bin (Join-Path $OutDir "$name.vram.bin") -Force
    python (Join-Path $dbx "tools\render_vga.py") --mem $bin --palette $pal --start 0 --out (Join-Path $OutDir "$name.png") | Out-Null
    $manifest += [ordered]@{ shot = $i; time = (Get-Date).ToString("o"); png = "$name.png"; vram = "$name.vram.bin" }
    Write-Host "kaappaus $i/$Shots valmis"
    if ($i -lt $Shots) { Start-Sleep -Seconds $IntervalSec }
}
$manifest | ConvertTo-Json | Set-Content (Join-Path $OutDir "manifest.json") -Encoding UTF8
Write-Host "valmis: $OutDir"
