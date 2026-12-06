# Flat-buildin todellinen pelitesti (1:1, näkyvä ikkuna)

Ajettu `dist/flat`-buildiin komennolla:

```powershell
Godot --path dist/flat --script res://tools/real_playtest.gd -- `
  --dir=C:/AI_Projektit/SC-REFORGED --demo
```

Fly-only-uudelleenajo korjattujen kertoimien kanssa:

```powershell
Godot --path dist/flat --script res://tools/real_playtest.gd -- `
  --dir=C:/AI_Projektit/SC-REFORGED --demo --skip-conv
```

Kuvat ja `report.txt`: `shots/playtest/`.

## Vaihe 1 — kaikki keskustelut, jokainen paikka

- 256/256 keskustelua käytiin läpi demostaautomatiikalla (~7,3 min).
- Kuvia joka 8. keskustelusta: `conv_000.png` … `conv_248.png`.
- Eri paikat (esim. Gwen baarissa `conv_000`, Sternin toimisto `conv_040`)
  renderöityvät oikealla alkuperäisellä pixel-artilla, kasveilla ja
  tekstityksellä. Kysymykset vastataan automaattisesti (`--demo`).
- Yksi tunnettu varoitus: keskustelun 99 ääni `2ai437` puuttuu → tekstitiming
  fallback toimii. Saman on kirjannut `conversation_test.gd` (1/2338 puuttuu).

## Vaihe 2 — MISN-1A alusta loppuun autopilotilla, 1:1

Ensimmäinen ajo (ennen korjauksia) päättyi 9 minuutin lentorajaan, mutta
eteni reittipisteeseen 3/4. Kuvissa näkyi ilmataistelu (`IN RNG`, `R 3.8`,
`C 411`), AMRAAM-kulutus 4→1 ja runko 100 % koko ajan.

Havaitut korjattavat asiat:

1. **`render_priority` yli maksimin** (`cockpit_windows.gd` 300,
   `cockpit_instruments.gd` 150). Godotin maksimi on 127; yli menevä arvo
   asetetaan hiljaa nollaksi, jolloin seurantaikkuna ja mittarit piirtyvät
   väärin. Korjattu: 127 / 124.
2. **Autopilotin zoom-climb-stalli**: taistelussa kone kiipesi toistuvasti
   ~5 km korkeuteen, nopeus romahti 21 m/s:iin ja sykli toistui. Korjattu
   energiasuojalla `flight_scene.gd`:ssä: alle 210 m/s ei enää kiivetä
   kohteen yläpuolelle vaan tasoitus ja täysi kaasu.
3. **Ase lista yhdellä rivillä** (`cockpit_instruments.gd`): monirivinen
   lista ja testi päivitetty.
4. **Flat-buildin OpenXR-ikkuna**: ratkaistu erillisillä buildeillä
   (`Rakenna_Buildit.ps1`). Flat-buildissa ei ole `[xr]`-osiota.

## Fly-only-uudelleenajo (kaikki korjaukset, 25 min raja)

Tulos (`shots/playtest/report.txt`):

```
elapsed=608.4s
result=success
reason=Landed at base.
mission=Mauritania
file=MISN-1A
stats=[["Flight time", "10:01"], ["Targets destroyed", "3 / 3"],
       ["Air kills", 3], ["Ground kills", 0], ["Wingman kills", 0],
       ["Rounds fired", 0], ["Missiles fired", 6], ["Bombs dropped", 0],
       ["Hull", "100 %"], ["Wingmen", "2 / 2"]]
problems=0
```

Lentoaika simuloi **1:1-reaaliaikaa** näkyvässä ikkunassa; kuvat joka
5. sekunnista `flight_001.png` … `flight_055.png`. Reittipisteet etenivät
1/4 → 4/4, minkä jälkeen autopilot siirtyi laskeutumiseen (`ap=land`) ja
laski koneen maahan. Energiasuoja poisti toistuvan zoom-climb-stallin.

Debrief-UI on erikseen kuvattu tiedostoon `shots/playtest/debrief_ui.png`
(`--debrief=2`): "MISSION INCOMPLETE", reitti, radiolog ja tilastot
näkyvät, painikkeet toimivat. Autopilotin onnistuneen lennon debrief-kuva
`flight_debrief.png` otettiin liian aikaisella framellä (tumma tausta ennen
UI:n asettelua), mutta se ei ole pelibugi.

## Testisarja

`Aja_Testit.ps1 -Taydet 1` → 33/33 yksikkötestiä OK, approach OK,
MISN-1A `result=success`, 0 vikaa.
