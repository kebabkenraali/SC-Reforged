# Alkuperäisen pelin ohjaamo-opas (referenssi)

Lähde: [Strike Commander User Manual, ManualMachine](https://manualmachine.com/gamespc/strikecommander/1119047-user-manual/),
sivut 32–39 ("Cockpit Instruments"). Tässä on **omin sanoin** kirjoitettu
yhteenveto siitä, mitä mittareita alkuperäisessä pelissä on ja miten ne
vastaavat meidän toteutustamme. Manuaalin tekstiä tai kuvia ei kopioitu.

## HUD

 manuaalin mukaan HUD näyttää:

- **nopeusnauha vasemmalla** (10 solmun välein, T = true / C = calibrated) ja sen alla Mach-luku sekä kaasun asento (MIL 1 … AFT 5),
- **korkeusnauha oikealla** (100 jalan välein): viiva = korkeus merenpinnasta, `>`-karetti = korkeus maasta,
- **suuntanauha alalla**: kiinteä viiva = nykyinen suunta, `V` = seuraavan reittipisteen suunta,
- **G-voima vasemmassa yläkulmassa** (nykyinen ja maksimi),
- **GEAR / FLAPS / BRAKE oikeassa yläkulmassa**,
- **aseet ja jäljellä olevat määrät vasemmassa alakulmassa**, `IN RNG` sen alla,
- **R (etäisyys), C (lähentyminen) ja D (matka reittipisteeseen)** oikealla,
- keskellä **pitch ladder + velocity vector**, sekä `FUEL`, `STALL` ja `PULL UP`,
- asemoodit: DGFT, SRM, MRM, STRF, I-R, CCIP ja CCRP.

Meidän `hud.gd` toteuttaa suurimman osan: nopeus-, korkeus- ja suuntanauhat,
G-luvut, GEAR/FLAPS/BRAKE, FUEL/STALL, aseet, `IN RNG`, `R`, `C`, `D`, Mach-luku,
kaasun asento (THR 1-5 + AB, alkuperäisen MIL/AFT-asteikko) sekä
`MISSILE WARNING`, TWI/RAW-scope ja CCRP-palkit.

## MFD-näytöt

Kaksi MFD:tä voivat näyttää: ilma-ilma-tutkan, ilma-maa-tutkan, kommunikaation,
vauriot, asevaraston, kohteen/asekameranäkymän. Alkuperäisen ohjaamon
istuinnäkymän referenssikuvissa ilmatutka on kojelaudan ylävasemmalla pyöreällä
scope-näytöllä; vasemmanpuoleisessa alimmassa MFD:ssä näkyvät asekuvat ja
jäljellä olevat määrät.
`cockpit_windows.gd`:n kohdeseurantaikkuna vastaa manuaalin "Gun Camera View"
-näkymää (kohteen läheltä, 15 000 jalan sisällä).

## TWI / RAW scope

Manuaalin mukaan TWI sijaitsee **HUD:n vasemmalla puolella ja alla**; se näyttää
passiivisesti tutkasäteilyn lähteet: kolmio = viholliskone (pisteet = sukupolvi),
timantti = ohjus, neliö = SAM, ympyrä = AAA. Meillä on nyt TWI-paneeli `hud.gd`:ssä: ympyrä HUD:n vasemmalla alapuolella,
kolmio = lentokone, neliö = SAM, ympyrä = AAA, kohdistettu uhka korostuu.
`MISSILE WARNING` -teksti täydentää sitä. Visuaalinen todiste aktiivisesta
uhkasta: `shots/twi_crop.png` (kolmio ja TWI-teksti näkyvät).

## Muut olennaiset havainnot

- **Invisible cockpit** -vaihto: HUD ja aktiiviset MFD:t jäävät näkyviin vaikka
  ohjaamo poistetaan. Meidän `--cam=2` tekee saman.
- **Realistic Flight** -asetus koskee vain F-16:ta ja vähentää työntövoimaa 20 %
  sekä lisää siipivastusta 20 %. Tämä tukee meidän `realistinen`/`arcade`-jakoa;
  kertoimet on toteutettu `aircraft.gd`:ssä ja `flight_scene.gd`:ssä.
- Tactical Operationsin F-22 voi kantaa vain kaksi AMRAAMia ja kaksi Sidewinderiä;
  meidän `Weapons.loadout()`-data noudattaa tehtävän PART-tietoja.

## Seuraavat sovitukset

1. Lisää TWI/RAW-paneeli HUD:n vasempaan alakulmaan (khaki/amber ikonit).
2. [x] Mach- ja throttle-lukemat nopeusnauhan alla (2026-12-18: `M%.2f` ja `THR 1-5 + AB`).
3. CCRP-palkit on toteutettu `game/scripts/ui/ccrp_overlay.gd`:ssä osana
   pommin seurantaikkunaa (death dot, fall line ja lähentyvät palkit).
   Visuaalinen todiste: `shots/ccrp_viewport.png` (480×270, death dot ja
   kaksi palkkia näkyvät).
4. Säädä realistisen moodin F-16-kertoimet (-20 % thrust, +20 % drag) manualin mukaan.
