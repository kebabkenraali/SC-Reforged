# Koko pelin läpimenotesti (näkyvä ikkuna) - 2026-12-08

Tavoite: ajaa peli alusta eteenpäin automaattisesti - kaikki keskustelut/huoneet ennen ja
jälkeen jokaisen tehtävän, lentotehtävät autopilotilla, loputtomat ammukset ja kuolemattomuus
uusintayrityksissä - ja kirjata todisteet siitä, mikä toimii ja missä 1:1 ei täyty.

## Ajo

```
Godot_v4.7.2-stable_win64.exe --path "game" --auto=campaign --campaign_auto --autopilot --fast --god --dir=C:/AI_Projektit/SC-REFORGED
```

- `--auto=campaign`      : uusi kampanja alusta (intro + ensimmäinen tukikohta)
- `--campaign_auto`      : automaatti klikkaa base-ruudut/keskustelut/hotspotit ja lentää tehtävät
- `--autopilot`          : lentotehtävät automaattisesti + loputtomat ammukset
- `--fast`               : 10x simulaationopeus (vain testiajo)
- `--god`                : pelaajan lentokone ei tuhoudu (uusi yritys = tuhoutumaton kone)
- `--dir=...`            : alkuperäinen pelidata (read-only)

Koodimuutokset tässä istunnossa, jotka mahdollistavat automaattisen läpimenon:
- `game/scripts/ui/base_screen.gd`: hotspot-prioriteetti `Fly/Mission Pool > Talk > Enter > Transport > Go outside/Return > Save/Look`
  ja busy-korjaus: kun toiminto valmistuu, seuraava hotspot samasta ruudusta valitaan (kaikki keskustelut käydään).
- `game/scripts/ui/conversation_player.gd`: keskustelut etenevät automaattisesti myös `--auto=campaign`-käynnistyksissä.
- `Aja_Demo.bat`: demokäynnistys ajetaan nyt automaattisena (`--campaign_auto --autopilot --fast -- --demo`).

## Todisteet

- Loki: `tmp/testit/lapimeno_visible.log` (+ `_err.log`)
- Kuvakaappaukset: `tmp/testit/lapimeno_kuvat/` (watcher ottaa ruudun vaihtuessa / säännöllisesti)

## Keskustelut ennen/jälkeen tehtävien (tarkistuslista)

Jokaisessa tukikohdassa käydään läpi:
- [ ] Office / Barracks (menevätkö sisään ja takaisin)
- [ ] Talk to Miguel / Gwen / Janet / Virgil (kaikki hahmot, valinnat)
- [ ] Selim's (jos saatavilla)
- [ ] Transport to Strike Base -> Mission Pool -> Fly Mission
- [ ] Briefing -> loadout -> lento
- [ ] Debrief -> paluu tukikohtaan -> seuraava stage

## Tulokset (täydennetään ajon edetessä)

| Vaihe | Tila | Huomiot |
|---|---|---|
| Intro/cutscene |  |  |
| Ensimmäinen tukikohta |  |  |
| MISN-1A |  |  |
| Debrief |  |  |
| Stage 0 -> 1 |  |  |
| ... |  |  |

## Ajetut yritykset

### Yritys 1 (harmaaruutu)
- Oire: käyttäjä näki vain harmaan "Strike Commander Reforged (DEBUG)" -ruudun.
- Syy: kaksi skriptivirhettä edellisistä muokkauksista:
  1. `base_screen.gd`: `best_priority` käytettiin ennen määrittelyä (Parse Error).
  2. `conversation_player.gd`: `var auto_advance` -rivi oli väärässä sarkaimessa (Parse Error) ja koko `main.gd` jäi kääntymättä.
- Korjaus: `var best_priority := priority_order.size()` lisätty; keskustelujen automaattitarkistus keskitetty `_is_auto()`-funktioon (`--demo` tai mikä tahansa `--auto*`-lippu, molemmista argumenttilähteistä).
- Varmistus: `--headless --quit-after 120` → 0 SCRIPT ERROR -riviä.

### Yritys 2 (jumi tukikohdassa)
- Oire: peli jäi Wildcat Basen ensimmäiseen ruutuun; hotspotit eivät aktivoituneet itsestään.
- Syy: `base_screen.gd` tarkisti automaatiliput vain `--`-jälkeisistä käyttäjäargumenteista (`get_cmdline_user_args`), mutta `--campaign_auto` annetaan ennen `--`.
- Korjaus: `_auto_flag()` tarkistaa molemmat lähteet (`get_cmdline_args()` + `get_cmdline_user_args()`) ja kattaa `--autoplay`, `--campaign_auto`, `--autopilot` ja kaikki `--auto*`.

### Yritys 3 (automaatti etenee)
- Auto kävi läpi tukikohdan keskustelut (Miguel, Gwen, Janet), hangaarin (Virgil), parakin ja siirtyi Strike Baseen (cutscenet est12, trans0, est10 näytettiin).
- `Fly Mission` → MISN-1C-lento käynnistyi (F-16 cockpit liitetty).
- Prosessi päättyi kesken lennon ilman crash-jälkeä (ei virhettä lokissa). Exit-koodi selvitetään yrityksessä 4.

### Yritys 4
- Sama ajo exit-koodin talteenotolla (`tmp/testit/lapimeno4.log`, `lapimeno4_exit.txt`).
- Tulos: MISN-1A lento päättyi onnistuneesti debriefiin (käyttäjän ruutukaappaus):
  `MISSION ACCOMPLISHED - Mauritania (MISN-1A) - Landed at base.`
  Payment 2500 k$, flight time 18:12, targets 3/3, air kills 2, wingman kills 1,
  missiles fired 8, hull 100 %, fuel 36 %, wingmen 2/2.
  Debriefissä oli valinnat `Fly again` / `Back to base` - kumpaakaan ei klikattu automaattisesti,
  joten ajo pysähtyi siihen (prosessi päättyi myöhemmin).

### Debrief-automaatti (lisätty)
- `game/scripts/ui/debrief.gd`: automaattiajossa debrief näytetään 2,5 s, sitten
  - `result == "success"` → `Back to base` (main_menu-signaali)
  - muuten (`incomplete` / `failed`) → `Fly again` (uusi yritys; `--god`-ajossa kone ei tuhoudu)

### Yritys 5 (sammutettu)
- Jatko tallennuksesta: `--auto=continue --campaign_auto --autopilot --fast --god`
- Loki: `tmp/testit/lapimeno5.log`, exit: `tmp/testit/lapimeno5_exit.txt`.

### Keskustelujen näkyvyys (korjaus)
- `conversation_player.gd`: automaattitilassa rivit ohitettiin yhden framen jälkeen. Nyt **näkyvässä** ajossa jokainen rivi näytetään luonnollisen kestonsa ajan (äänen pituus) ja valinnat jäävät 0,8 s ruudulle ennen automaattivastausta. Headless-ajot pysyvät nopeina (ei odotusta).

### 3 yrityksen sääntö (lisätty)
- `debrief.gd`: automaattisessa ajossa epäonnistuminen lentää tehtävän uudelleen, mutta **kolmannen epäonnistumisen jälkeen tappio hyväksytään** ja siirrytään seuraavaan vaiheeseen (`DEBRIEF: giving up after 3 attempts, continuing the campaign`). Onnistuminen nollaa laskurin.
- `--god`-ajossa kone ei tuhoudu, joten epäonnistuminen tulee lähinnä tehtävätavoitteen/törmäyksen kautta.

### Keskustelujen toiston esto (korjaus)
- `base_screen.gd`: aiemmin kun kaikki ruudun hotspotit oli käyty, lista nollattiin ja sama keskustelu (esim. Farhadin yes/no) voitiin käydä yhä uudelleen.
- Nyt käydyt hotspotit muistetaan **koko vaiheen (stage) ajan** kaikissa ruuduissa: sama keskustelu ei toistu vaikka pelaisi huoneesta ulos ja takaisin.
- Kun vaiheen kaikki hotspotit on käyty, valitaan vain **navigaatio** (Fly, Mission Pool, Transport, Go outside, Enter, Return, Go back) - ei enää Talk/Look-toistoja.

### Yritys 6 (sammutettu, korvattiin yrityksellä 7)
```
Godot_v4.7.2-stable_win64.exe --path "game" --auto=continue --campaign_auto --autopilot --god --dir=C:/AI_Projektit/SC-REFORGED
```
- **Ei `--fast`**: keskustelut/cutscenet näkyvät normaalinopeudella, jotta kuvakaappaukset ja huomiot ehtivät syntyä.
- Loki: `tmp/testit/lapimeno6.log`
- Kuvakaappaukset: `tmp/testit/lapimeno6_kuvat/` (watcher 10 s välein, vain muuttuneet ruudut, tiedostonimet `shot_NNNNN.png`, loki `watcher.txt`).
- Kuvien yhdistäminen keskusteluihin: lokista näkee cutscene-nimet (`CUTSCENE_VM: play() file=...`) ja base-ruudut (`BASE screen=... hotspots=[...]`), joten `watcher.txt`-aikaleimoilla kuvat saadaan kohdistettua jaksoihin.

### Yritys 7 (käynnissä, keskustelutoiston esto mukana)
```
Godot_v4.7.2-stable_win64.exe --path "game" --auto=continue --campaign_auto --autopilot --god --dir=C:/AI_Projektit/SC-REFORGED
```
- Loki: `tmp/testit/lapimeno7.log`
- Kuvat: `tmp/testit/lapimeno7_kuvat/` (watcher 10 s, vain muuttuneet ruudut)
- Tarkistus: sama keskustelu (esim. Farhad yes/no) ei saa näkyä toistuvasti; lokista lasketaan peräkkäiset toistot.

### Yritys 8 (käynnissä, koko passi alusta)
```
Godot_v4.7.2-stable_win64.exe --path "game" --auto=campaign --campaign_auto --autopilot --god --dir=C:/AI_Projektit/SC-REFORGED
```
- Uusi kampanja alusta (intro MID1 jne.), kaikki keskustelut näkyvinä, ei `--fast`-kiihdytystä.
- Loki: `tmp/testit/lapimeno8.log`; kuvat: `tmp/testit/lapimeno8_kuvat/`.
- Huomio: intro-cutscenessa (teltta) ei ole klikattavia hotspotteja - se etenee itsestään; interaktiivinen osa alkaa tukikohdasta.

### Yritys 10 (käynnissä, nopeutettu)
```
Godot_v4.7.2-stable_win64.exe --path "game" --auto=continue --campaign_auto --autopilot --god --speed=1.5 --fasttravel --dir=C:/AI_Projektit/SC-REFORGED
```
- `--speed=1.5`: 1,5x simulaationopeus.
- `--fasttravel`: lennossa siirrytään aina 10 km ennen seuraavaa waypointia (koko reitti ja kohtaukset käydään läpi nopeammin).
- Loki: `tmp/testit/lapimeno10.log`; kuvat: `tmp/testit/lapimeno10_kuvat/`.

### Yritys 11-12 (2x nopeus) ja jumi
- `--speed=2 --fasttravel`: kampanja eteni stage 1:stä stage 4:ään asti.
- Havaittu jumi stage 4 / screen 13: sama ruutu (Talk to Virgil / Return to hangar) toistui lokissa loputtomasti.
- Syy: kun vaiheen kaikki hotspotit oli käyty, automaatti valitsi yhä uudelleen samaa navigaatio-hotspotia, joka ei vaihtanut ruutua.
- Korjaus `base_screen.gd`: navigaatio-hotspotia yritetään enintään 2 kertaa per vaihe (`_nav_attempts`), sen jälkeen automaatti odottaa eikä klickaa silmukassa.
- Tallennus varmuuskopioitu: `%APPDATA%\Godot\app_userdata\Strike Commander Reforged\campaign_stage4_backup.json` (+ `tmp/testit/campaign_stage4_backup.json`), stage 4 / screen 14 / kassa 2350 k$.

### Yritys 13
- Jatko samasta tallennuksesta: `--auto=continue --campaign_auto --autopilot --god --speed=2 --fasttravel`
- Loki: `tmp/testit/lapimeno13.log`; kuvat: `tmp/testit/lapimeno13_kuvat/`.
- Havainto: 3 yrityksen sääntö toimi (`DEBRIEF: mission incomplete - attempt 2/3` -> Fly again).

### Lentokohtainen nopeutus (lisätty)
- `main.gd`: uusi `--flight_speed=N` nostaa `Engine.time_scale`-arvoa **vain lennon ajaksi** (tukikohta/keskustelut säilyttävät `--speed`-nopeuden) ja palauttaa sen lennon päätyttyä.

### Yritys 14 (käynnissä)
```
--auto=continue --campaign_auto --autopilot --god --speed=2 --flight_speed=10 --fasttravel
```
- Keskustelut 2x, lennot 10x + waypoint-pikamatka.
- Loki: `tmp/testit/lapimeno14.log`; kuvat: `tmp/testit/lapimeno14_kuvat/`.

## Tunnetut riskit ennakkoon

1. Mission completion -gate: aiemmassa ajossa "Mission accomplished" toistui, mutta stage pysyi 0:ssa (MISN-1C-silmukka). Jos sama toistuu, se on kriittinen 1:1-esto.
2. Näkyvä ajo ilman headless-valvontaa ei sisällä per-lento timeoutia; jos autopilot ei saa tehtävää valmiiksi, ajo voi jatkua pitkään.
3. Keskusteluvalintojen automaatti valitsee aina vaihtoehdon 0 (oletuspolku) - kaikkia haaroja ei käydä läpi yhdessä ajossa.
4. Loadout-ruutu ohitetaan automaattissa: kone lentää mallin oletusaseistuksella, ammukset loputtomat.
