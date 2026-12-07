# Työkalukartoitus (tooling)

Tämä dokumentti kattaa projektin työkalut kahdessa joukossa: **nykyiset**
(tässä työpuussa oikeasti käytettävissä olevat) ja **uudet** (agentit, MCP-palvelimet
ja areenan ulkoiset työkalut). Jokaisella rivillä on tila:

| Merkintä | Merkitys |
|---|---|
| **KÄYTÖSSÄ** | Asennettu ja käytetty tässä projektissa (tarkistettu tästä ympäristöstä). |
| **LUOTU** | Määritelty olemassa olevaksi (agentin rooli, konfiguraatio), mutta ei välttämättä vielä ajettu. |
| **SUUNNITELTU** | Päätetty toteuttaa; ei vielä käytössä. |
| **EI YHDISTETTY** | Ei ole tässä ympäristössä / ei kytketty. |

---

## 1. Käännös- ja ajoympäristö

| Työkalu | Versio | Tila | Huom |
|---|---|---|---|
| Godot | 4.7.2 (uusin vakaa) | **KÄYTÖSSÄ** | `tools/godot/Godot_v4.7.2-stable_win64.exe`; headless-ajoissa sama binaari kopioidaan temp-kansioon. |
| Python | 3.15.2 | **KÄYTÖSSÄ** | `C:\Python315\python.exe` (`python`). |
| Pillow | 13.0.0 | **KÄYTÖSSÄ** | Kuvankäsittely `tools/*.py`. |
| NumPy | 2.5.5 | **KÄYTÖSSÄ** | Kuvien vertailu. |
| ImageMagick | 7.1.2 (Q16 HDRI) | **KÄYTÖSSÄ** | `magick`. |
| Blender | 4.5.15 LTS | **KÄYTÖSSÄ** | `tools/blender-4.5.15-windows-x64` (portable). |
| libRealSpace | master `2690b2b` | **KÄYTÖSSÄ** | Referenssikopio `tools/librealspace` (layout, opkoodit). Alkuperäinen layout on sama kuin tagissa `vr_build_020`. |
| Git | käytössä | **KÄYTÖSSÄ** | Työpuun hallinta. |

**Ilmoitetut ulkoiset versiot, joita ei ole tässä ympäristössä:**

| Työkalu | Ilmoitettu versio | Tila tässä työpuussa |
|---|---|---|
| Ghidra | 12.2 | **KÄYTÖSSÄ** (asennettu 7.12.2026: `C:\AI_Projektit\ghidra_12.2_PUBLIC`; projekti `alkuperainen_purku/ghidra_project`) |
| Java | ilmoitettu 25.0.5.1+2 | **EI YHDISTETTY** – paikallinen `java` on 21.0.13.1 LTS (Ghidra 12.2 toimii sillä) |
| FFmpeg | 9.1 | **EI YHDISTETTY** – ei PATHissa; projektissa on käytetty `imageio-ffmpeg`iä tai Hybrid-asennusta |
| faster-whisper | 1.2.1 | **EI YHDISTETTY** – ei asennettu tähän Pythoniin |

---

## 2. Projektin työkalut (nykyiset)

### Godot-ympäristön skriptit

| Joukko | Määrä | Tila |
|---|---|---|
| `game/tools/*.gd` (tutkimus- ja renderöintiskriptit: `render_f16_pit`, `render_cockpit_parts`, `capture_gauges`, `mission_chain`, `mission_docs`, `dump_ckpt_raws`, `conv_text`, `mission_order`, `scan_selim`, …) | 41 | **KÄYTÖSSÄ** |
| `game/tests/*.gd` (yksikkö- ja integraatiotestit) | 64 | **KÄYTÖSSÄ** (`Aja_Testit.ps1`) |

### Python-työkalut

| Joukko | Määrä | Tila |
|---|---|---|
| Juuren työkalut: `asset_audit.py`, `derive_photo_gain.py`, `gen_f16_panel.py`, `make_demo.py`, `make_f16_cockpit.py` | 5 | **KÄYTÖSSÄ** |
| `tools/cutscenes/` (DOS/JEMM-emulaattori, aikajanatalletus ja -renderöinti: `probe_to.py`, `render_tl.py`, `record_video.py`, `render_mp4.py`, `compare.py`, `dump_grafiikat.py`, `generate_all.py`, `shp.py`, …) | 14 | **KÄYTÖSSÄ** |
| `tools/origin_rle/` (`rle.py`, `cli.py`, `__init__.py`) – Origin-RLE-dekooderi/-kooderi | 3 | **KÄYTÖSSÄ** |
| `tools/decompile/` (merkinnällinen disassembler alkuperäisille EXE:ille) | 2 | **KÄYTÖSSÄ** |
| `tools/tests/` (`test_asset_audit.py`) | 1 | **KÄYTÖSSÄ** |

### Muut työkalut

| Työkalu | Polku | Tila |
|---|---|---|
| Originator v0.3.07c (ulkoinen Origin-data-katselin) | `tools/originator/` | **KÄYTÖSSÄ** (paikallinen, gitignored) |
| PowerShell-ajurit (`Aja_Testit.ps1`, `Rakenna_Buildit.ps1`, `Aja_Kaikki_Lennot.ps1`, …) | juuri | **KÄYTÖSSÄ** |

---

## 3. Agentit (LUOTU)

Kuusi agenttia, jokaisella rooli ja rajoitus. Ne ovat määritelmiä: roolia
noudatetaan työskentelyssä, mutta ne eivät ole erillisiä prosesseja.

| # | Agentti | Rooli | Rajoitus |
|---|---|---|---|
| 1 | **Viktor "The Disassembler" Korhonen** | Binääri- ja koodianalyysi: kutsuketjut, funktiot, datan alkuperä. | Ei saa väittää mitään ilman kooditodistetta; ei muokkaa alkuperäisiä binaareja. |
| 2 | **Sofia "The Archaeologist" Niemi** | Data, formaatit, assetit, sisällön rekonstruointi. | Ei saa päätellä käyttäytymistä datasta yksin; alkuperäisdataa ei kopioida versionhallintaan. |
| 3 | **Elias "The Runtime Hunter" Lehtinen** | Ajonaikainen todistus: lokit, toistettavuus, ruudulla tapahtuva. | Ei hyväksy pelkkää teoriaa; vaatii toistettavan ajon tai lokin. |
| 4 | **Oskari "The Builder"** | Remake-toteutus: prototyyppi ennen seuraavaa kierrosta. | Ei aloita uutta järjestelmää ennen kuin edellinen on todennettu; ei arvaa alkuperäisdataa. |
| 5 | **Markus "The Purist" Laine** | Alkuperäispariteetti: mikä poikkeaa, mikä puuttuu. | Ei hyväksy "näyttää hyvältä" -väitettä ilman vertailua alkuperäiseen. |
| 6 | **Emilia "The Player" Koski** | Pelaajakokemus: onko selkeää, huomaako pelaaja sen. | Ei hyväksy teknistä demoa pelin sijaan; ei debug-valikoita pelaajan reitille. |

Tuottaja (käyttäjä) ratkaisee erimielisyydet ja päättää prioriteetin.

---

## 4. MCP-palvelimet (SUUNNITELTU)

Kolme palvelinta on määritelty, mutta **niitä ei ole kytketty tähän ympäristöön**
(EI YHDISTETTY: istunnossa ei ole Ghidra-, Binary Ninja- eikä GitHub-MCP-työkaluja).

| Palvelin | Siirto | Osoite / komento | Tila |
|---|---|---|---|
| Ghidra MCP | stdio | `uvx` (Ghidra MCP -paketti) | **SUUNNITELTU** |
| Binary Ninja MCP | HTTP | `http://127.0.0.1:24642/mcp` | **SUUNNITELTU** |
| GitHub MCP | HTTP | `https://api.githubcopilot.com/mcp/` | **SUUNNITELTU** |

Valmis konfiguraatiolohko (geneerinen `mcpServers`-muoto; tarkista oman
asiakkaan skeema, esim. OpenCode käyttää `opencode.json`-tiedostoa):

```json
{
  "mcpServers": {
    "ghidra": {
      "command": "uvx",
      "args": ["ghidra-mcp"]
    },
    "binary-ninja": {
      "url": "http://127.0.0.1:24642/mcp"
    },
    "github": {
      "url": "https://api.githubcopilot.com/mcp/"
    }
  }
}
```

Huom: Ghidra MCP vaatii toimivan Ghidran ja Javan (tässä ympäristössä EI
YHDISTETTY, ks. luku 1). Binary Ninja MCP vaatii käynnissä olevan Binary Ninjan
portissa 24642. GitHub MCP vaatii tunnistautumisen.

---

## 5. Areenan ulkoiset työkalut (SUUNNITELTU)

Reverse Engineering Arena 3.0:n työkaluarsenaali. Mikään näistä ei ole tässä
työpuussa käytössä lukuun ottamatta mainittuja poikkeuksia.

| Työkalu | Omistaja areenassa | Tila |
|---|---|---|
| Ghidra MCP | Viktor | **SUUNNITELTU** |
| Binary Ninja MCP | Viktor | **SUUNNITELTU** |
| IDA Pro | Viktor | **EI YHDISTETTY** (kaupallinen, ei asennettu) |
| DOSBox-X Debugger | Viktor / Elias | **SUUNNITELTU** |
| QuickBMS | Sofia | **EI YHDISTETTY** |
| RAD Video Tools | Sofia | **EI YHDISTETTY** |
| FFmpeg | Sofia | **EI YHDISTETTY** tässä ympäristössä |
| Hex Workshop | Sofia | **EI YHDISTETTY** |
| RenderDoc | Elias | **EI YHDISTETTY** |
| Frida | Elias | **EI YHDISTETTY** |
| Process Monitor / API Monitor | Elias | **EI YHDISTETTY** |
| Godot | Oskari | **KÄYTÖSSÄ** (4.7.2) |
| Unity / Rider / Visual Studio | Oskari | **EI YHDISTETTY** |

---

## 6. Todistepisteet ja hyväksyntä

Löydös hyväksytään vasta kun neljä todistetta ovat koossa:

| Todiste | Vaatimus | Esimerkki tässä projektissa |
|---|---|---|
| **CODE** | Kooditodiste: funktio, polku tai rakenne, joka selittää asian. | `sc_shape.gd`, `mission_vm.gd`, `_autopilot_land()`. |
| **DATA** | Datatodiste: alkuperäisestä datasta luettu arvo tai rakenne. | `RAWS INFO (84,112)`, NORM 36×32, `CONV 202` -tarjous. |
| **RUNTIME** | Ajonaikainen todiste: testiloki, ajo tai toistettava tulos. | `Aja_Testit.ps1`: koko sarja 0 vikaa; täysi MISN-1A-lento `success`. |
| **PROTOTYPE** | Toimiva vastine remakessa. | HUD, tutka, briefing, Selim's-sopimuksen valinta/tallennus. |

**CODE + DATA + RUNTIME + PROTOTYPE = 4/4** → löydös hyväksytään.
Sen jälkeen sovelletaan **tuottajan lakia**: jos löydöksellä voi rakentaa
paremman remaken, Oskari rakentaa prototyypin ennen kuin seuraava
tutkimuskierros alkaa. Jos ei, löydös ei ole vielä valmis.

### Nykyinen tilanne

- Ohjaamo/HUD: CODE ✅ DATA ✅ RUNTIME ✅ (testit) PROTOTYPE ✅ → **4/4**
- Selim's-sopimus: CODE ✅ DATA ✅ RUNTIME ✅ PROTOTYPE ✅ → **4/4**
- Laskeutuminen (kampanjapaluu): CODE ✅ DATA ✅ RUNTIME ✅ PROTOTYPE ✅ → **4/4**
- Visuaalinen hyväksyntä: RUNTIME puuttuu (kuvaa ei ole tarkistettu) → ei vielä 4/4.

---

## 7. Ylläpito

Kun työkalu lisätään tai poistetaan, päivitä tämä tiedosto ja vaihda tila-merkintä.
Alkuperäistä pelidataa ei koskaan muuteta: kaikki työkalut lukevat sitä
(`C:\AI_Projektit\SC-REFORGED` tai pelaajan oma asennus).
