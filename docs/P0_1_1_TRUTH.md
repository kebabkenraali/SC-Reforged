# P0 - "1:1" määritelmä (Strike Commander Reforged)

Date: 2026-12-07

## Päätös (työmääritys)

Tämän projektin "1:1 DOS-pelin kanssa" tarkoittaa:

1. **Käyttäytymis-identtinen (ensisijainen)**
   - Samat pelisäännöt ja lopputulokset samoissa tilanteissa: tehtävän aloitus, tavoitteet, radiot/eventit, onnistuminen/epäonnistuminen, debrief, kampanjan eteneminen, tallennus/jatko.
   - Sama data luetaan alkuperäisistä tiedostoista (read-only).

2. **Kokemus-identtinen (ensisijainen)**
   - Pelaaja tunnistaa saman pelin: valikot/flow, briefing, cockpit/HUD, ohjaustuntuma, ääni/radio/cutscene-ajoitus, tehtävän kulku.
   - Pienet modernit erot sallittuja vain jos ne eivät muuta pelilogiikkaa (resoluutio, FPS, input-laitteet, convenience-asetukset).

3. **Visuaalisesti/äänellisesti lähellä (todennettava)**
   - Alkuperäinen sisältö näytetään/soitetaan oikein datasta. Ei omia satunnaisia assetteja alkuperäisen tilalle.

## Ei vaadita
- Bitti-identtinen binääri, DOS-muisti/JEMM/EMS-käyttäytyminen, tai sama EXE.
- DOS-asentimen (INSTALL.EXE) kopiointi; moderni Setup/data-tarkistus riittää.
- Pikseli-identtinen renderöinti, jos logiikka/sisältö ja tuntuma täsmäävät (mutta erot dokumentoidaan).

## Hyväksyntäkriteeri (per kohta)
Kohde on "1:1 hyväksytty" vain kun:
- **CODE**: toteutus olemassa.
- **DATA**: käyttää alkuperäistä dataa oikein.
- **RUNTIME**: ajettu/toistettu.
- **VISUAL/USER**: käyttäjä on tarkistanut (kun kyse UI/cockpit/cutscene/intro).
- **DOS-REF**: avainpoluille on DOS-referenssi (video/screenshot/logi/kuvaus) vertailuun.

## Käytännön mittarit
- 47 kampanjatehtävää (MLST) + muut mission-tiedostot: parity-matriisi täytetty.
- Boot/menu/brief/fly/debrief/save -polut: DOS-referenssi + portti-referenssi + erot listattu.
- 0 kriittistä "pelin lopettavaa" parity-bugia avainpoluissa.
- Käyttäjä hyväksyy: intro/boot-kokemus, MISN-1A, Selim, yksi carrier/escort, debrief.

## Tunnetut poikkeamat (kirjataan eksplisiittisesti)
- Portti käynnistyy Godotissa, ei SCCD/INSTALL/MENU/STRIKE EXE-ketjulla (SCCD semantiikka mallinnetaan).
- Modernit kontrollit/resoluutiot/VR/SBS ovat lisäominaisuuksia.
