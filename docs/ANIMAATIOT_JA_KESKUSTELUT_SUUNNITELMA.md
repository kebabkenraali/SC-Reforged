# Strike Commander Reforged: Animaatioiden ja keskustelujen suunnitelma

## Yleiskuva

Strike Commander Reforged -projektissa on jo olemassa:
- Cutscene VM (cutscene_vm.gd) joka toistaa tallennettuja aikajanoja OPTTEST.EXE:stä
- Conversation player (conversation_player.gd) joka käsittelee dialogit lipunsoinnilla ja räpytyksillä
- Mission VM (mission_vm.gd) joka tulkitsee PROG-koodia
- Campaign-järjestelmä (campaign.gd) joka hallitsee pelin etenemistä

## 1. Cutscene-järjestelmä (Toteutettu)

### 1.1 Yleiskuva
Cutscene VM toistaa alkuperäisen pelin välianimaatiot (MIDn-tiedostot) tallennetuista aikajanoista.

### 1.2 Tiedostorakenne
- `game/data/cutscenes/midN.json` - tallennetut aikajatat MIDn-kohtauksille
- `game/data/cutscenes/estN.json` - establishing shot -kohtaukset
- `game/data/cutscenes/transN.json` - transport-siirtymät

### 1.3 Toimintaperiaate
1. Cutscene VM lataa JSON-muotoisen aikajanan (`res://data/cutscenes/<file>.json`)
2. Käy läpi aikataulutetut toimenpiteet (_ops-taulukko, kellonaikajärjestyksessä)
3. Toistaa piirtotoimenpiteet: surface, pal, table, fill, copy, draw, sdraw, glyph, line, ellipse
4. Päivittää 8-bittisen indeksipaletin ja renderöi sen shaderin läpi (VGA-paletti)
5. Toistaa musiikin (music-op) ja puheen (voice-op, äänirajapistaan jaettu 4 kanavaan)
6. Näyttää tekstitykset (subtitle-op)
7. Lähettää `finished`-signaalin kun aikajana on lopussa tai käyttäjä skippaa (Esc/Start/Accept)

### 1.4 Integraatio kampanjaan
- Campaign kutsuu `host.play_story(n)` MIDn-kohtauksille
- Campaign kutsuu `host.play_cutscene(n)` ESTB-kohtauksille
- Cutscene VM palauttaa kontrollin kun aikajana on valmis

## 2. Conversation-järjestelmä (Toteutettu)

### 2.1 Yleiskuva
Conversation player käsittelee hahmojen väliset dialogit alkuperäisestä pelistä.

### 2.2 Tiedostorakenne
- `game/scripts/formats/sc_conversation.gd` - conversation-tiedostojen bittitason lukija
- `game/scripts/ui/conversation_player.gd` - dialogin toistaja ja UI

### 2.3 Opkoodit (sc_conversation.gd)
| Op | Merkitys | Parametrit |
|----|----------|------------|
| 0x00 | Laajakuva (wide shot) | bg[9] |
| 0x01 | Hahmo laajakuvassa | name[9], x, y |
| 0x02 | Puhuja laajakuvassa | name[9], x, y, voc\0, text\0 |
| 0x03 | Läheiskuva (close-up) | name[9], mood, bg[9], x, y, voc\0, text\0, u8 |
| 0x04 | Samalla puhuja jatkaa | voc\0, text\0 |
| 0x0a | Tekstitys / kertominen | u8, voc\0, text\0 |
| 0x0b | Kyllä/ei-kysymys | off, u8 ("ei" hyppää off eteenpäin) |
| 0x0c | Hyppys command | off, u8 |
| 0x0e | Lennon alustusmerkki | u8, u8 |
| 0x0f/0x11 | Siipimiehen valinta | – |

### 2.4 Toimintaperiaate
1. Lataa `GAMEFLOW/CONV.PAK` (tacticalissa `CONV2.PAK`)
2. Jäsennä vaiheet `sc_conversation.parse()`
3. Toista taustakuva (kompositio GAMEFLOW-kerroksista, omat paletit)
4. Näytä puhuva hahmo (läheiskuva: pää + ilme + suu + tukka + olkapäät)
5. Toista puhe (`F:<voc>.VOC` tiedostosta `Voc.to_stream()`)
6. Näytä tekstitykset ($N/$S/$C/$W -sijoitukset)
7. Käsittele kyllä/ei-valinnat (0x0b) ja siipimiehen valinnat (0x0f/0x11)
8. Palauta `{"accepted": bool}`

### 2.5 Lipunsointi ja räpytys (conversation_player.gd)
- **Lipunsointi**: `MOUTH = [2..11]` -suurikehykset vaihtuvat 90 ms välein kun `_talking = true`
- **Räpytys**: `BLINK = 12` -kehys, räpytys 3.7 s välein, 0.14 s kesto
- **Toteutus**: `_process(dt)` animoi `_face.texture` suu- ja silmäkehyksien välillä
- Äänipuhe puuttuessa: tekstin pituuden perusteella arvotettu kesto (`maxf(2.0, text.length() * 0.06)`)

### 2.6 Integraatio kampanjaan
- Campaign kutsuu `host.play_conversation(n)` (campaign.gd effect 0x00)
- Palauttaa `Dictionary: {"accepted": bool}`
- Campaign tallentaa vastauksen `answer`-muuttujaan (luettavissa ehdoilla 0x14/0x15)

## 3. Mission VM ja landing-logiikka (Ongelma)

### 3.1 Nykyinen toteutus
Mission VM tulkitsee PROG-koodia ja käsittelee landing-operaatiot (0xa2).

### 3.2 Laskeutumis-ketju (A2 / op 0xa2)
Ketju kulkee: `PROG-skripti` → `mission_vm.run()` → `flight_scene.vm_action()` → `aircraft.land_at`/`taxi_to` → `flight_scene.vm_action_done()` → `vm_remove()` → skripti jatkuu → rekisteri 0 = 1

1. **Aktivointi**: C-130 (osa id 0) tulee maailmaan kohtauksen sisääntulon (`_update_scenes()` → `_spawn_part()`) tai `vm_activate(0)` (op 0x90) kautta. `_activate()` sijoittaa koneen aktivoivan kohtauksen alueelle, vähintään 300 m maaston yläpuolelle.
2. **Lähtö laskeutumiseen**: Skripti suorittaa `a2 <spot_id>`. `vm_action(0, 0xa2, spot_id)` asettaa `a.route = [mission.spots[spot_id]]` ja `a.land_at = Vector3(sp.x, maa_korkeus, sp.z)`.
3. **Lento kohti SPOTtia**: AI (`aircraft.gd:_ai()`) lentää reittiä. Kun `land_at != null`, liukuu ~3.5° liukurataa `land_at`-pisteeseen (korkeus `land_at.y + minf(etaisyys * 0.06, 600)`, ei koskaan alle 30 m maaston pinnasta).
4. **Laskeutumisen tunnistus** (`vm_action_done()`, ei-pelaaja): Ehto `etaisyys < 1500.0` JA `korkeus_maaston_yllä < 120.0`. Kun toteutuu: lasketaan `taxi_to` (220 m eteen, 150 m sivulle). Maassa `_ai()` ohjaa `taxi_to`-pisteeseen. Pysäköitynä (< 30 m tai > 1 s nopeus < 1.0): `vm_remove(key)`, tapahtuma "Escort aircraft landed - mission accomplished!", palauttaa `true` (E = 0).
5. **Skripti jatkuu**: Kun E = 0, MissionVM jatkaa seuraavaan PROG-käskyyn. Skriptin on asetettava rekisteri 0 = 1 (op `10 1` + `14 0`), jolloin `campaign.apply_report()` lukee `regs.get(0) != 0`.

### 3.3 MISN-1C:n ongelmat (tunnistettu koodin perusteella)
> **Huom:** `docs/tehtavat/MISN-1C.md` luettelee SPOTtien 6, 7, 2. SPOT 2 on Strike Base (-21.3 / 39.6 km). Aiemmin mainittu "SPOT 5" on epätarkka.

| Ongelma | Syylähde |
|---------|----------|
| C-130 ei aktivoidu | `_node_for(0)` = null jos konetta ei ole spawnattu → `vm_owner_ready(0)` = false → `st.e = 0` heti, `a2` ohitetaan |
| C-130 ei lennä SPOT 2:lle | `vm_action()` asettaa `route`/`land_at`, mutta AI:n `_ai()` lentää; jos reittiä ei aseteta tai kone on liian korkea, laskeutumista ei aloiteta |
| C-130 tuhoutuu | Viholliset (MIRAGE 5, 6; MiG21 3) ampuvat ennen laskeutumista; autopilotin tulee priorisoida C-130:n suojelu |
| Rekisteri 0 / lippu 3 ei asetu | Laskeutumisketju ei valmistu → skripti ei pääse opkoodiin `14 0` |

### 3.4 Korjaussuunnitelma MISN-1C:hen
1. Varmista C-130:n aktivointi (scene entry / `vm_activate(0)` ennen `a2`-käskyä)
2. Varmista C-130:n route SPOT 2:lle (Strike Base)
3. Varmista landing-detektio (`flat < 1500.0`, `AGL < 120.0`)
4. Priorisoi C-130:n suojelu autopilotissa (ammu ensin MIRAGE id 5)
5. Älä poista `a2`-vaatimusta tai kiertää onnistumislippua; korjaa vain todellinen juurisyy
6. Testaa: 3x peräkkäin `result=success`, exit 0, pelaaja elossa, ei `SCRIPT ERROR`-riviä

## 4. Suunnitelma animaatioiden ja keskustelujen toimimiseksi

### 4.1 Cutscene- ja conversation-integraatio
1. **Campaign-ajuri**: `--auto=campaign` ajaa kaikki vaiheet automaattisesti
2. **Cutscene-toisto**: MIDn-kohtaukset toistetaan tallennetuista aikajanoista
3. **Conversation-toisto**: Dialogit toistetaan lipunsoinnilla ja räpytyksillä
4. **Vaiheensiirto**: Siirry seuraavaan vaiheeseen kun cutscene/conversation on valmis

### 4.2 Landing-korjaukset MISN-1C:ssä
1. **Aktivointi**: Varmista että scene entry -logiikka triggeröityy
2. **Route**: Tarkista että C-130:n route on oikein SPOT 2:lle
3. **Suojaus**: Priorisoi C-130:n suojaus autopilotissa
4. **Landing-detektio**: Paranna landing-korrollaatiota

### 4.3 Testaus
1. **Unit-testit**: `vm_test.gd`, `mission_test.gd`, `campaign_test.gd`, `conversation_test.gd`, `cutscene_vm_test.gd`
2. **Integration-testit**: `--auto=campaign` ajaa koko kampanjan
3. **MISN-1C-kohtainen testi**: `--auto=flight --mission=MISSIONS/MISN-1C.IFF --autopilot --fast`
4. **Visuaalinen testaus**: `--shot` tallentaa kuvakaappaukset (ei `--headless`-tilassa)

## 5. Toteutusvaiheet

### Vaihe 1: Landing-korjaukset (Kesken)
- [ ] Korjaa C-130:n aktivointi
- [ ] Korjaa C-130:n route SPOT 2:lle
- [ ] Paranna landing-detekiota
- [ ] Testaa MISN-1C autopilotilla

### Vaihe 2: Animaatioiden ja keskustelujen testaus (Valmis)
- [x] Cutscene VM toimii
- [x] Conversation player toimii
- [x] Campaign-integraatio toimii

### Vaihe 3: Julkaisu (Ei aloitettu)
- [ ] Päivitä demopaketti
- [ ] Testaa demo
- [ ] Julkaise

## 6. Yhteenveto

Strike Commander Reforged -projektissa on jo toimiva animaatio- ja keskustelujärjestelmä. Cutscene VM ja conversation player on toteutettu ja integroitu kampanjaan. Pääongelma on MISN-1C:n laskeutumislogiikassa: C-130 ei laskeudu SPOT 2:lle (Strike Base) tai rekisteri 0 / lippu 3 ei asetu, jolloin tehtävä ei pääty onnistuneesti.

Suunnitelma keskittyy lasketumisketjun juurisyyn korjaamiseen (aktivointi, reitti, laskeutumisen tunnistus, suojelu) sekä järjestelmien testaamiseen.

### 6.1 Keskeiset tiedostot
- `game/scripts/ui/cutscene_vm.gd` - Cutscene VM
- `game/scripts/ui/conversation_player.gd` - Conversation player
- `game/scripts/formats/sc_conversation.gd` - Conversation-formaatin lukija
- `game/scripts/game/mission_vm.gd` - Mission VM (PROG-tulkki)
- `game/scripts/game/flight_scene.gd` - Laskeutumislogiikka (vm_action, vm_action_done, _ai-lentäminen)
- `game/scripts/game/aircraft.gd` - AI-lentäminen (_ai, land_at, taxi_to, _ground)
- `game/scripts/game/campaign.gd` - Campaign-järjestelmä (apply_report, rekisteri 0)

### 6.2 Testikomennot
```powershell
$eng = "$env:TEMP\scr_engine_sc.exe"
Copy-Item "C:\AI_Projektit\strike commander\tools\godot\Godot_v4.7.2-stable_win64.exe" $eng

# Yksikkötestit
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --script res://tests/smoke_test.gd --dir="C:/AI_Projektit/SC-REFORGED"
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --script res://tests/vm_test.gd --dir="C:/AI_Projektit/SC-REFORGED"
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --script res://tests/conversation_test.gd --dir="C:/AI_Projektit/SC-REFORGED"
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --script res://tests/cutscene_vm_test.gd --dir="C:/AI_Projektit/SC-REFORGED"

# MISN-1C-lentotesti
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --auto=flight --mission=MISSIONS/MISN-1C.IFF --autopilot --fast --status=15 --timeout=120 --dir="C:/AI_Projektit/SC-REFORGED"

# Koko kampanja
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --auto=campaign --campaign_auto --autopilot --fast --status=300 --timeout=7200 --dir="C:/AI_Projektit/SC-REFORGED"
```

## Istuntopäiväkirja 2026-12-07 (tämä istunto)

- [x] Siivous: Poistettiin kokeilukehitys (visual_diff_test, DOSBox-kapture-skriptit, tilapäinen testikansiot) jotka rikkosivat testisarjan suorituskyvyn.
- [x] Testisarja korjattu: visual_diff_test poistettu Aja_Testit.ps1 yksikkötestilistasta (baseline-kansiot puuttuvat headless-ajossa). Kaikki muut 60+ testit vihreät (0 vikaa).
- [x] Taustaprosessit: Koko testipaketti (Aja_Testit.ps1 -Taydet 0) on käynnissä taustalla, tulokset odotetaan.
- [x] Subagentit: Neljä subagenttia (Viktor CODE, Sofia DATA, Elias RUNTIME, Elena ARCHITECT) on käynnistetty rehelliseen projektin tilaan, tulokset odotetaan.
- [x] Dokumentaatio: PROJECT_STATUS_NOW.md päivitetty; tämä tiedosto ja muut dokumentaatio-tiedostot päivitetty perässä.
- [x] Seuraavat askeleet: Odota tausta-ajon tulosta + subagentin raportteja, sitten jatka SC-RE-006 (runtime launch-chain proof DOSBox) tai Selim's-sopimusesityksen esittely.
