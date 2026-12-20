# Oracle-testauksen protokolla v1.0 (asiantuntijakonsultin suositus, sovitettu)

Tarkoitus: estää tilanne, jossa remake "näyttää oikealta" mutta käyttäytyy eri
tavalla kuin alkuperäinen DOS-versio. DOS-versio = oracle, Godot-portti =
testattava järjestelmä.

Luokitukset: PASS / PARTIAL / FAIL / UNKNOWN sekä todistetyypit
HAVAINTO / TODISTE / TULKINTA / HYPOTEESI / SPECIFIKAATIO / OPEN.

## 1. Oracle-hierarkia

| Oracle | Ympäristö | Käyttö | Status |
|---|---|---|---|
| A – Golden | GOG DOSBox 0.74 | kampanja, pelaaminen, visuaalinen vertailu | lopullinen totuus |
| B – Instrumentation | DOSBox-X + MCP-debugger | muistidumpit, breakpointit, VRAM-kaappaus, rekisterit | mittauslähde |
| C – Static | SC.dat / TRE / IFF / EXE | formaattitulkinta | todiste, ei käyttäytymistotuus |

## 2. Toistettavuus

Jokainen testi kirjaa: seed, difficulty, pilot profile, aircraft, mission id,
version. Sama syöte → sama tulos.

## 3. Testitasot

| Taso | Todentaa | PASS-kriteeri |
|---|---|---|
| T0 Smoke | käynnistyy | mission loaded, no crash |
| T1 Kampanja | branching, economy, promotion, debrief | sama seuraava tehtävä |
| T2 Mission Runtime | objective flags, triggerit | täsmälleen samat tulokset |
| T3 Spawn Oracle | aika/paikka/tyyppi | ±1 s, ±5–10 m |
| T4 AI Oracle | target selection, engage, retreat | sama päätös (ei sama frame) |
| T5 Flight Oracle | IAS/ALT/G/turn rate/fuel | poikkeama < 5 % |
| T6 HUD Oracle | luettava tieto | sama arvo, ei sama sprite |
| T7 Render Oracle | visuaalinen vastaavuus | SSIM > 0.90 |

## 4. Artefaktit (vakioidut tiedostot)

`telemetry.json`, `events.json`, `spawns.json`, `campaign.json`,
`savegame.bin`, `screenshots/`.

## 5. Hyväksymisrajat

- Kampanja: 100 %, ei toleranssia
- Tavoitteet: 100 %, ei toleranssia
- Spawnit: ±1 s / ±5 m
- Fysiikka: < 5 %
- Polttoaine: < 2 %
- Rahatalous: täsmälleen sama

## 6. PASS-statuksen ehdot

PASS vain jos: (1) DOS-mittaus olemassa, (2) Godot-mittaus olemassa,
(3) diff alle rajan, (4) testi toistettu 3 kertaa identtisin tuloksin.
Muuten PARTIAL.

## 7. Uusi luokka: EMULATED

Kun toiminta vastaa alkuperäistä mutta alkuperäistä toteutusta ei tunneta
(esim. portin ADI/ICP/kamerat), merkintä on EMULATED tai INTERPRETED –
ei koskaan PASS.

## 8. Prioriteettijärjestys (oracle-resurssit)

1. Campaign Flow
2. Mission Runtime
3. Savegame
4. Spawn System
5. AI Behavior
6. Flight Physics
7. HUD Logic
8. Cockpit Logic
9. Renderer
10. Pixel Parity

## 9. Ensimmäinen automatisoitava sprintti

Vain neljä datapistettä: MISN-1A, MISN-1C, campaign.json, spawns.json.
Kun ne ovat täysin automaattisia, syntyy ensimmäinen aito "Oracle PASS"
-ketju, jonka päälle 47 tehtävän regressiotestaus rakennetaan.

## 10. Projektisääntö

**Yhtään uutta formaattia ei pureta ennen kuin nykyinen KPI-alue voidaan
mitata automaattisesti.**

## Sovitus tähän projektiin (mitattu 2026-12-09)

- Oracle B toimii: DOSBox-X 2026.10.01 + MCP-debugger; VRAM-luku korjattu
  (MEMDUMPBIN-offset 16-bit → GDT-selektorin kantaa vaihdetaan).
- Oracle A toimii: GOG DOSBox 0.74 ikkunan BitBlt-kaappaus.
- Tiedossa: DOSBox-X:n ikkuna näyttää lentoruudun mustana; lokissa
  `Segment limit violation` -kaatuma lentotilassa.
- Portin spawn-taulukko mitattavissa (`SPWN`-rivi `--log`-tilassa).

## Toistokynnys (päätös 2026-12-20)

Matriisin "toimii / rikki" -tuomio vaatii toistoja:

- **Onnistuminen:** 3 ajoa (enemmistö riittää) ennen kuin merkitään toimivaksi.
- **Epäonnistuminen:** 5 ajoa ennen kuin merkitään rikki.
- Siemenet **11 / 22 / 33** kirjataan joka ajosta.

Perustelu: sama tehtävä voi antaa eri tuloksen eri siemenillä tai buildilla
(esim. MISN-1B oli ennen 5/5 failed ja on nyt 3/3 success). Yksi ajo ei riitä.
