# Vahinkojärjestelmä alkuperäisessä RealSpace/Strike Commanderissa

Lähteet: oma paikallinen `tools/librealspace` -referenssitoteutus (Remi Leonardin
julkaistu GitHub-projekti, aktiivinen; Fabien Sanglardin libRealSpace on arkistoitu)
sekä alkuperäinen pelidata. Kaikki alla oleva on luettu koodista tai datasta,
ei oletettu. Polut ovat `tools/librealspace/src/...`.

## 1. Mistä koneen kestokyky tulee

`RSEntity::parseREAL_OBJT_JETP_WEAP_DAMG_SYSM` (`realspace/RSEntity.cpp:854-870`):

- `FORM:JETP/FORM:WEAP/DAMG/SYSM`-chunkista luetaan ensin `u16 life` (otsake),
  sitten N kappaletta **18 tavun järjestelmätietueita**:
  - `u16 pv` – järjestelmän kestopisteet
  - `char[8] sub_system` – alajärjestelmän nimi (esim. `ENGINE`, `LWING`, `GUN`)
  - `char[8] main_system` – pääjärjestelmän nimi
- **Koneen kokonaiskesto = kaikkien järjestelmien pv-arvojen summa**
  (koodin kommentti: "Vie de l'avion : somme des points de ses systèmes").
- Pienempi `DAMG` ilman `SYSM`:ää luetaan yhdeksi tavuksi (`health`), ks.
  `RSEntity.cpp:644-656`.
- Järjestelmänimet löytyvät myös omasta dokumentistamme `docs/ASSET_MAP.md:55`
  (FUSELAGE/RADAR/ENGINE/BRAKES/HYDRLIC/FUEL/FLAPS/AILERON/RUDDER/ELEVATOR...).

## 2. Aseiden vahinko

`RSEntity::parseREAL_OBJT_MISS_WDAT` (`RSEntity.cpp:384-390`): WDAT:sta
`u16 damage` (offset 0) ja räjähdyssäde. Sama kenttä, jonka portti lukee
(`Weapons.apply_wdat`).

## 3. Miten osuma kohdistetaan

`SCMissionActors.cpp:380-420` (pelaaja/AI) ja `:760-798` (yleinen):

1. `damage = weapon->obj->wdat->damage`.
2. Jos kohteella on kone: arvotaan **satunnainen pääjärjestelmä** ja sen sisältä
   **satunnainen alajärjestelmä**, ja sen pv:tä vähennetään vahingon verran
   (ei alle nollan).
3. **Kokonaiskestosta (`health`) vähennetään sama vahinko.**
4. Kun kokonaiskesto ≤ 0: kone tuhoutuu (räjähdys + mahdollinen heittäytymisviesti,
   joka riippuu lentäjän attribuutista `VB`).

Maakohteet käyttävät samaa kokonaiskestoa (entiteetin DAMG), ilman järjestelmäarpoja.

## 4. Mitä järjestelmävahinko tekee

- **Lentoominaisuudet heikkenevät** (`SCJetpPlane.cpp:817-859`):
  `componentGain()` laskee järjestelmän nyky/alku-suhteen ja siitä johdetaan
  `g_engine`, `g_fuel`, `g_wing` (LWING+RWING), `g_elevator`, `g_rudder`,
  `g_aileron` – siis moottorin teho, polttoaine, siipi/nosto-ohjaus, peräsin
  ja siivekkeet heikkenevät sitä mukaa kun niiden pv:t laskevat.
- **AI:n moraali laskee** (`SCAIBrain.cpp:321-338`): jos yksikin järjestelmä on
  vahingoittunut, pisteistä vähennetään 100 (lisäksi polttoaine ja käskyjen
  pitäminen vaikuttavat).
- **Ohjaamon DAMG-sivu näyttää vauriot** (`SCCockpit.cpp:1437-1454`): jokainen
  järjestelmä, jonka pv < maksimi, piirretään; osittain vaurioitunut eri värillä
  kuin täysin menetetty (0).

## 5. Miten meidän porttimme eroaa

- Portti käyttää **yhtä Kill Number -lukua konetta kohden** (`Weapons.kill_number`,
  Playtester's Guiden taulukosta). Se vastaa periaatteessa alkuperäisen
  järjestelmien summaa, mutta:
  - **järjestelmäkohtaisia vaikutuksia ei ole** (moottori, siivet, peräsin jne.
    eivät heikkene yksittäin),
  - **AI:n moraalia ei ole**,
  - DAMG-sivu ei näytä järjestelmäkohtaisia vaurioita.
- Aseiden kokonaisvahinko ja räjähdyssäde tulevat samoista WDAT-kentistä.
- F-16:n Kill Number puuttuu taulukosta → oletus 100 (guiden mukaan 77 omana,
  36 vihollisena) – avoin kohta, käyttäjäpäätös.

## 6. Avoimet kysymykset

- Mitkä järjestelmät ovat pelaajan F-16:ssa ja kuinka suuri niiden summa on
  (verrattuna guiden 77/36-lukuun)?
- Vaikuttavatko järjestelmävauriot alkuperäisessä myös aseisiin/tutkaan
  (WEAP/DAMG-sivun lisäksi)?
- Kannattaako porttiin lisätä järjestelmäkohtainen vahinkomalli – se olisi
  huomattava lisäys mutta toisi alkuperäisen DAMG-sivun ja lentoominaisuuksien
  heikkenemisen.
