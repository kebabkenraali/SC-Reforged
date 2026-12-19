# Keskustelu- ja huonekuvan tarkistus — 7.12.2026

Tämä on lisäraportti [KESKUSTELU_ANIMAATIO_AUDIT_2026-12-02.md](KESKUSTELU_ANIMAATIO_AUDIT_2026-12-02.md):n auditointiin. Raportti perustuu koodilukuihin, renderöintitesteihin ja testiajoihin, ei pikselikuvaan; tämän mallin suorittamisessa ei voi tarkistaa käyttäjän kuvatiedostoja katsomalla.

## Käyttäjän ongelma

Käyttäjä raportoi, että joissain keskustelukuvissa on viallista ihmisrenderöintiä ja huonekuvissa puhuvat hahmot / siluetit sisältävät viallisia ihmisiä; toisissa kuvissa väitetysti näkyy vain torso eikä päätä. Ongelmaa ei voitu vahvistaa edellisillä automaattisilla "ei tyhjiä kuvia" -testeillä, koska ne eivät tarkista ihmisen rakennetta eivätkä pikselitäsmäisyyttä.

## Mitä renderöintikoodi todella piirtää

### Lähikuvat `_show_closeup`

- `ConversationPlayer._face_image()` koostaa kerrostetut kasvokuvan järjestyksessä `[0, expression, mouth, 1, 34]`.
- `frame0` = pää; `expr` / mood = ilme; `MOUTH = [2..11]` = suu; `BLINK = 12` = suljetut silmät; `1` (`HAIR`) = tukka / otsa; `34` (`SHOULDERS`) = olkapäät.
- `_face_still`, `_mouth_frames`, `_blink_tex`, `_mouth`, `_face` käyttävät samaa paikkaa `at`, palettia ja kasvokuvaosaa.
- `_process()` animoi suuta `_mouth_frames`-kuvilla ja räpytystä `_blink_tex`:lla; puheen päätyttyä palautetaan `_face_still`.
- `_show_closeup()` korvaa laajakuvan kasvot ja tyhjentää edellinen puhuja `_clear_talker()`:lla; `_show_wide()`, `_clear_talker()`, narration (`0x0a`) poistavat vanhan kasvot; narration ei renderöi uutta ihmistä. `_clear_talker` ei itsessään siivoa `_figures`-huonekuvia; ne säilyvät, jos niitä ei poista `_show_wide` / `_show_closeup`.

### Kasvomääritykset

- Kaikki 1 717 keskustelun `op03`-lähikuvavaihetta tarkistettiin source-renderöinnillä. `frame0` (pää) kontribuoi pikseleitä kaikkiin; ei kuvaa, joka olisi vain torso ilman päätä.
- `frame1` ja `frame34` ovat hahmokohtaisia valinnaisia kerroksia, eivät pakollisia. Osalla hahmoilla `FULL==NO-HAIR` / `FULL==NO-SHOULDERS`, mutta pää + torso perusta tulee `frame0`; "ei `frame1`" ei yksinään tarkoita pään puuttumista.
- Kaikki `op03`-puhujanimet kuvautuvat `gf.faces`-tauluun; `NO_FACE`-tapauksia `op03`:lla ei löytynyt. Varianttinimet `air1`, `air2`, `airwing1`, `billy1`, `virgil1`, `men1`, `stern2`, `tex1`, `janet1`, `gwen1`, `lyle1`, `miguel1`, `walt1`, `red1`, `far` jne. esiintyvät myös muissa opkoodeissa, mutta ne eivät poista lähikuvan kasvoja silloin kun `op03` valitsee base-nimen.
- Conversation39 (`stern` + `air`, 9 kuvausta) renderöityi pää+torso; per-name vertailu 9/9 vastaa nykyistä synkronista kaappausta nimittäin. `--demo` käytössä automaattinen eteneminen ei jätä kuvaushetkeä tunnistamattomaksi nimitetyssä vaiheessa.

### Huonehahmot `_add_figure` / `op_01`

- Kaikki `op01`-nimet kuvautuvat `gf.figures`-tauluun; ei puuttuvia hahmoshapeja.
- `gf.figures` sisältää omat laajakuva-hahmoshapesit, erillisiä keskustelu­lähikuvien shapesista; ei tarvitse renderöidä `gf.faces`-kasvokerroksia uudelleen.
- Olemassa oleva `_figure_image()` -kompositori renderöi eksplisiittisesti `[0, 1, 34]`; `conversation_test` vaatii tämän sopimuksen: `frame0` + `frame1` (hius/turve) + `frame34` (olkapäät). Pelkän frame0-renderöinniksi muuttaminen **kumosi tämän sopimuksen** ja tuotti4 `conversation_test`-vikaa; kokeilu on peruttu eikä lähdekoodia korjattu.
- Kaikkien huonekuvien kuvatasoartifakteja ei voi päätellä ilman katselmaa. Pikselitason testi kertoi vain kompositorin sisällön, ei että minkään tietyn ihmisen kasvot/siluetti ovat käyttäjän hyväksymän "ehjät". Shape-skannaus osoitti, että hahmoshapesit sisältävät pään + rungon kuvia; joillain full-screen shapessa on erillisiä `1..6`-kerroksia, joita nykyinen staattinen renderöinti ei käytä. Ei ole todistettu että ne aiheuttaisivat käyttäjän viallisia kuvia.
- `op01` hahmoiden renderöinti ei saa sekoittaa `_add_figure`-huonekuvia `_face`-lähikuvien suu/ilme/räpytyslogiikkaan.

## Tekninen korjaus, joka on jo tehdyssä muutoksessa

Tämä korjaus koskee **kuvakaappaus­ajoitusta**, ei käyttäjän viallisia henkilökuvan alkuosia. Ennen muutosta `visual_sweep._capture_visual_step` odotti kaksi `process_frame`:a ennen kuvausta, mutta `signal.emit()` ei pysäytä keskustelua. Kuva per kuvan nimi voi näyttää toista / myöhempää vaihetta — esimerkiksi eri puhujaa, eri kehon kohtaa tai torso-osaversiota.

Nykyinen muutos:

1. `ConversationPlayer._present_visual_step()` odottaa yhteensä kaksi `process_frame`:a ennen `visual_step_presented.emit`; sivupohja + renderöinti + valinnat ovat ehjiä.
2. `visual_sweep._capture_visual_step()` kaappaa synkronisesti samalla hetkellä; ei kaksi viivästyvää framea jolloin keskustelu ehtisi vaihtua.
3. Kuvan nimi `conv_N_step_K_op_XX` vastaa siis keskustelun vaihetta, ei myöhempää kuvaa.

Sama muutos ei lisää ihmisen puuttuvia kasvokerroksia eikä korjaa alkuperäistä kuvadataa. Jos käyttäjän olemassa olevassa kuvassa näkyy vain torso, kuva on joko luotu vanhalla kaappausversiolla, kuvaus vaihe jossa ei ole kasvota, laajakuva/narration, valintaruutu, `_figure_image` ei ole käytetty tai erillinen pikseli-/asset-vika — ei kuvaus arviointi mikä kertoo kumpi.

## Testit 7.12.2026

- `.\Aja_Testit.ps1 -Taydet 0 -Data 'C:/AI_Projektit/SC-REFORGED' -Only conversation_test` — `failures=0`, `SCRIPT ERROR=0`.
- `.\Aja_Testit.ps1 -Taydet 0 -Data 'C:/AI_Projektit/SC-REFORGED' -Only conversation_test,cutscene_vm_test` käytiin läpi kesken kumottu kokeilu; `cutscene_vm_test` vihreä, `conversation_test` tilapäisesti `failures=4`; kokeilu peruttu ja `conversation_test` ajettu uudelleen vihreäksi.
- Targeted `visual_sweep` kokeet: `state_capture_failures=0`, `final_capture_failures=0`, `blank=0`, `failures=0`; conversation39 per-name 9/9; op01-skannaus 184 huonekuva­vaihetta; closeup-skannaus 1717; kaikki `op01` / `op03` mappingit.
- Koko `Aja_Testit.ps1 -Taydet 0` testisarja + approach: **0 vikaa** testipaketin kokonaisuuden mukaan; `approach` tulostaa `result=incomplete`, `Landed at base. Objectives not completed.`, vaikka testikokonaisuus merkitsi osion `OK`. Kuva-artifakteja ei tarkistettu katselemalla.
- `git diff --check`: ei uusia whitespace-virheitä (hyväksyttävät LF→CRLF-varoitukset).

## Mitä pitää tehdä ja mitä ei

**Pitää:**

1. Käyttäjältä pyytetään täsmälleen keskusteluindeksi `conv_N`, vaihe `step_K`, opcode `op_XX`, hahmonimi, kuvatiedostonimi ja kuvassa näkyvä rikkoutuma. Tällöin kyseinen vaihe renderöidään erikseen `[0]`, `[0,1,34]` / kasvokerroksittain.
2. Uudelleenajettavat kuvat tulee generoida `visual_sweep`, jotta nimetty per-step kuva ei näytä myöhempää vaihetta.
3. Olemassa olevia `shots/`, `kuvakoosteet.html`, `shots/dialogue_audit_20261202`, `tmp/ruudut` kuvia ei muuteta automaattisesti; vanhat kuvat eivät todista nykyisen renderöijän tilaa.
4. Jos käyttäjän kohteena on alkuperäinen DOS-pikseliartifakti, verrataan kohdekuva renderöityä vaihekuvaa alkuperäisen DOS-kuvaan; nykyiset testit eivät tätä tee.

**Ei pitäisi:**

1. Poistaa `_figure_image()` `frame1` + `frame34` -kerroksia perustelulla "vain pää puuttuu"; conversation-testit ja shape-tarkistukset kumoavat sen.
2. Merkata käyttäjän viallisia ihmisiä korjatuiksi pelkän `failures=0`, `conversation_test`, tai ei-tyhjän testin perusteella.
3. Merkata "kaikki kuvat käsin tarkastettu"; ei käynnistetä mallikuvan katselua.
4. Väittää koko kampanjan / kaikkien lennokkien / kaikkien47 tehtävien 1:1 valmistumista keskustelukuvan testeistä.
5. Lähettää laajoja massa­dokumentointiuudelleenkirjoituksia ennen käyttäjän erillistä pyyntöä commitista; tämä päivitys ei commitoi.

## Kokonaisprojektin rehelliset rajaukset

- Koko tekninen testisarja vihreä ei todista visuaalista 1:1-kattavuutta, ei kaikkia47 tehtäviä pelattuna, ei kaikkia lennokkia kaikkien ohjaamon tilojen kautta.
- Campaign auto-run pääsi MISN-1C-kohtiin tietyillä ajoilla; MISN-1C ajo hyökkäyksen jälkeen osu `--timeout=1500`, ei debriefiin eikä kampanjaedistymään. Kampanja ei automaattisesti käy läpi loput tehtävät.
- Original-data vertailu, DOSBox-X-pikselivertailu per keskustelu ja DOSBox-X vertailu mittakaavalle kaikissa SC-RE-osissa eivät ole tehty; dokumentaatio erottaa vahvat tiedot hypoteeseista.
- Dokumentointi kertoo mitä on testattu ja mitä ei; viimeisin tämän työjakson täydentävä honest roundtable ei väitä enempää.
