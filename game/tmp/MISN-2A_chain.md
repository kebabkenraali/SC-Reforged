# MISN-2A – tapahtumaketju

Generoitu `tools/mission_chain.gd`:llä pelin omasta datasta. Sisältää alkuperäistä tekstiä: älä jaa.

## 1. Kampanja (GAMEFLOW)

Kampanjan tehtävänumero: **3** (`0c 3`).

### Vaihe 4 (stage id 4)

Saapumisefektit:
- `26 2` op 26 2
- `18 0` op 18 0
- `0d 5` next stage = 5
- `00 30` conversation 30
- `01 14` base screen 14

Ruutu 11, sprite 13:
- `01 13` base screen 13

Ruutu 11, sprite 14:
- `01 14` base screen 14

Ruutu 11, sprite 6 (vaatii lippu 0=0):
- `08 4` establishing shot 4
- `08 0` establishing shot 0
- `01 6` base screen 6

Ruutu 11, sprite 5 (vaatii lippu 60=1, lippu 80=0, lippu 110=0, lippu 125=0):
- `00 29` conversation 29
- `06 110` set flag 110

Ruutu 11, sprite 19 (vaatii lippu 0=0, lippu 109=0):
- `00 42` conversation 42
- `06 109` set flag 109

Ruutu 11, sprite 12 (vaatii lippu 0=1):
- `00 34` conversation 34
- `0c 3` select mission 3
- `16 1` FLY selected mission

Ruutu 13, sprite 11:
- `01 11` base screen 11

Ruutu 13, sprite 16 (vaatii lippu 0=0, lippu 60=0):
- `0a 60` IF flag set 60
-   `00 32` conversation 32
- `1e 0` ELSE
-   `00 33` conversation 33
- `1f 0` ENDIF

Ruutu 13, sprite 16 (vaatii lippu 60=1, lippu 125=0):
- `00 235` conversation 235
- `06 125` set flag 125

Ruutu 13, sprite 128:
- `19 0` ledger 0

Ruutu 13, sprite 112:
- `13 0` kill board 0

Ruutu 14, sprite 11:
- `01 11` base screen 11

Ruutu 14, sprite 104:
- `10 0` save

Ruutu 14, sprite 136:
- `11 0` load

Ruutu 14, sprite 107:
- `01 107` base screen 107

Ruutu 14, sprite 135:
- `01 135` base screen 135

Ruutu 107, sprite 14:
- `01 14` base screen 14

Ruutu 107, sprite 0:
- `01 14` base screen 14

Ruutu 135, sprite 14:
- `01 14` base screen 14

Ruutu 135, sprite 0:
- `01 14` base screen 14

Ruutu 6, sprite 0:
- `08 1` establishing shot 1
- `08 2` establishing shot 2
- `08 5` establishing shot 5
- `01 11` base screen 11

Ruutu 6, sprite 1:
- `01 1` base screen 1

Ruutu 1, sprite 6:
- `01 6` base screen 6

Ruutu 1, sprite 9 (vaatii lippu 0=0):
- `00 36` conversation 36
- `06 0` set flag 0
- `22 21` op 22 21
- `22 23` op 22 23
- `01 1` base screen 1

Ruutu 1, sprite 9 (vaatii lippu 0=1):
- `00 37` conversation 37
- `01 1` base screen 1

Ruutu 1, sprite 7:
- `01 7` base screen 7

Ruutu 7, sprite 1:
- `01 1` base screen 1

### Keskustelut


#### Keskustelu 30

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | stern | 2ST009.VOC | $N, the hardest part of command is disciplining those you care for. |
| 2 | stern | 2ST010.VOC | It's a tough lesson, and you might as well learn it now. |
| 3 | stern | 2ST011.VOC | That's why I wanted you present for Janet's reprimand. |
| 4 | air | 1AI084.VOC | I understand, sir. |
| 5 | air | – |  |
| 6 | janet1 | 3JA096.VOC | Reporting as ordered, Commander. |
| 7 | stern | 2ST012.VOC | Janet, I'll get straight to the point. |
| 8 | stern | 2ST013.VOC | You know you weren't authorized to destroy those buildings. |
| 9 | stern | 2ST014.VOC | We accomplished our objective without the added destruction. |
| 10 | stern | 2ST015.VOC | I cannot allow that kind of behavior. |
| 11 | janet | 3JA016.VOC | Commander, they ripped us off. |
| 12 | janet | 3JA017.VOC | The Mauritanian government deserved what it got. |
| 13 | stern | 2ST016.VOC | Not from my outfit. |
| 14 | stern | 2ST017.VOC | I won't stand for impulsive, slipshod actions like this, Page. |
| 15 | stern | 2ST018.VOC | I'm going to be watching you... |
| 16 | stern | 2ST019.VOC | ...and I don't want any more slips like this. |
| 17 | stern | 2ST020.VOC | You're both dismissed. |

#### Keskustelu 29

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | billy | 1BI152.VOC | Hey, $C, did you see the stuff we recovered from that storehouse? |
| 2 | billy | 1BI153.VOC | We nabbed a few crates of missiles... |
| 3 | billy | 1BI154.VOC | ...including some AMRAAM's.  Talk about easy targeting! |
| 4 | billy | 1BI155.VOC | We also snagged some expensive looking computer parts. |
| 5 | billy | 1BI156.VOC | Virgil says we can dump it for good money. |
| 6 | billy | 1BI157.VOC | Not a bad run, $C. |

#### Keskustelu 42

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | air | 1AI160.VOC | So what's the news, Lyle? |
| 2 | lyle | 1LY018.VOC | This new tax is driving costs up in Istanbul, $N. |
| 3 | lyle | 1LY019.VOC | That means missions are going to be even harder to come by... |
| 4 | lyle | 1LY020.VOC | ...and customers won't have to take 'no' for an answer for very long. |
| 5 | air | 1AI161.VOC | We've always been on good terms with the fixers at Selim's before. |
| 6 | air | 1AI162.VOC | We're a good business risk. |
| 7 | air | 1AI163.VOC | Stern's always made it clear... |
| 8 | air | 1AI164.VOC | ...that when the Wildcats accept a mission and leave the bar... |
| 9 | air | 1AI165.VOC | ...they won't be back until it's finished. |
| 10 | lyle | 1LY021.VOC | But now it's going to be the cheapest squadron that gets the job... |
| 11 | lyle | 1LY022.VOC | ...and not necessarily the best. |
| 12 | lyle | 1LY023.VOC | That means that, if we're going to maintain our reputation... |
| 13 | lyle | 1LY024.VOC | ...we're going to have to do a lot of waiting for the right missions. |
| 14 | air | 1AI166.VOC | I'm not afraid to let some slide.  There'll always be work. |
| 15 | air | 1AI167.VOC | Speaking of which, I'm supposed to go to Selim's to get us a mission. |
| 16 | lyle | 1LY025.VOC | Good luck, then, $S. |
| 17 | air | 1AI168.VOC | Thanks, Lyle.  Catch you later. |

#### Keskustelu 34

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | (kertoja) | – | Wildcat Base -- 1500 hours |
| 2 | stern | 2ST034.VOC | $C, you need to suit up immediately. |
| 3 | stern | 2ST035.VOC | Janet just radioed in from her patrol... |
| 4 | stern | 2ST036.VOC | ...and that Learjet is going to be in soon. |
| 5 | stern | 2ST037.VOC | Unfortunately, there's activity around the TWP runway. |
| 6 | stern | 2ST038.VOC | They're putting up aircraft. |
| 7 | stern | 2ST039.VOC | Vixen is going to need support, and fast. |
| 8 | stern | 2ST040.VOC | Remember that you're to avoid conflict, if possible. |
| 9 | stern | 2ST041.VOC | Give them a scare, drop a few on their runway if you want to... |
| 10 | stern | 2ST042.VOC | ...but get those corporates to bug out. |
| 11 | stern | 2ST043.VOC | We're not out to destroy the place, though, and I don't want either of you hurt... |
| 12 | stern | 2ST044.VOC | ...so be careful out there. |

#### Keskustelu 32

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | virgil | 4VI243.VOC | Glad to see things went so well, $S. |
| 2 | virgil | 4VI244.VOC | We didn't collect our pay, but that equipment Gwen nabbed... |
| 3 | virgil | 4VI245.VOC | ...will fetch a pretty penny from the local arms merchants. |
| 4 | virgil | 4VI246.VOC | Still, costs are rising. Do you know how much... |
| 5 | virgil | 4VI247.VOC | ...but I see I'm boring you. |
| 6 | virgil | 4VI248.VOC | Look, all I ask is that, if you ever take over... |
| 7 | virgil | 4VI249.VOC | ...you remember that being the best has a high price. |

#### Keskustelu 33

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | virgil | 4VI254.VOC | Why not just drive a spike through my heart and have done with it, $S? |
| 2 | virgil | 4VI255.VOC | I can't believe you'd come back without a penny to show for the trip! |
| 3 | virgil | 4VI256.VOC | Can you even conceive of how much setting up a strike base overseas costs? |
| 4 | virgil | 4VI257.VOC | And the damage to the transport! |
| 5 | virgil | 4VI258.VOC | Gwen was lucky to squeak out of there in one piece... |
| 6 | virgil | 4VI259.VOC | ...but how are we going to pay to fix it? |
| 7 | virgil | 4VI260.VOC | We teeter on the edge of disaster, $N!  Bankruptcy! |
| 8 | air | 2AI585.VOC | We'll make it up on our next mission.  Stop worrying so much. |
| 9 | virgil | 4VI261.VOC | Not in this lifetime. |

#### Keskustelu 235

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | virgil | 4VI014.VOC | We got rid of the computer equipment you grabbed, $S. |
| 2 | virgil | 4VI015.VOC | Got over a million for it, in fact.  Not bad! |
| 3 | virgil | 4VI016.VOC | Stern was able to order some extra ordnance with the cash. |
| 4 | virgil | 4VI017.VOC | Keep up the good work. |

#### Keskustelu 36

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | muh | 5MU033.VOC | You seek guidance in your path? |
| 2 | air | 2AI558.VOC | I seek a mission, Muhammed. |
| 3 | muh | 5MU034.VOC | You are unfamiliar to me. |
| 4 | muh | 5MU035.VOC | For whom do you work, my young friend? |
| 5 | air | Z2AI559.VOC | I'm Stern's lieutenant. |
| 6 | air | 2AI560.VOC | He sent me here to find a mission. |
| 7 | muh | 5MU036.VOC | Excellent.  Global Oil wishes a squadron to strike a local refinery... |
| 8 | muh | 5MU037.VOC | ...owned by Transworld Petrochemical. |
| 9 | air | 2AI561.VOC | And how much damage would we be responsible for? |
| 10 | muh | 5MU038.VOC | Very little, Effendi.  This is a diversion only. |
| 11 | muh | 5MU039.VOC | It is merely intended to delay the landing of an incoming private jet. |
| 12 | muh | 5MU040.VOC | The plane will be carrying TWP board members... |
| 13 | muh | 5MU041.VOC | ...who are due at a board meeting to discuss a stock purchase... |
| 14 | muh | 5MU042.VOC | ...stocks which Global wishes to buy during the delay. |
| 15 | muh | 5MU043.VOC | The offered fee is three million American dollars. |
| 16 | air | 2AI562.VOC | All right then, Muhammed, we'll take the job. |
| 17 | muh | 5MU044.VOC | May Allah smile upon you. |

#### Keskustelu 37

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | muh | 5MU052.VOC | Welcome again. |
| 2 | muh | 5MU053.VOC | Why have you returned?  Is there some problem? |
| 3 | air | 2AI598.VOC | No problem, Muhammed.  Just wanted to verify some details. |
| 4 | muh | 5MU054.VOC | Ah.  You will strike a Transworld Petrochemical facility... |
| 5 | muh | 5MU055.VOC | ...in order to prevent a plane from landing. |
| 6 | muh | 5MU056.VOC | Damage is to be light... |
| 7 | muh | 5MU057.VOC | ...and the plane will not be harmed. |
| 8 | muh | 5MU058.VOC | The fee is three million American dollars. |
| 9 | air | 2AI599.VOC | Thank you, Muhammed.  We're on the job. |

Muut keskustelut, joiden äänitiedostot alkavat `2A`: 3, 10, 11, 12, 13, 14, 15, 16, 18, 19, 20, 21, 22, 24, 27, 28, 35, 38, 39, 40, 43, 44, 45, 46, 47, 53, 59, 60, 62, 65, 68, 76, 77, 78, 79, 80, 81, 82, 87, 93, 94, 95, 98, 99, 101, 102, 105, 108, 111, 112, 113, 114, 116, 117, 119, 120, 121, 122, 123, 124, 127, 129, 130, 132, 134, 135, 137, 138, 139, 144, 145, 150, 151, 152, 154, 155, 157, 165, 168, 171, 175, 195, 200, 205, 213, 214, 218, 219, 224, 226, 228, 231

## 2. Tehtävä MISN-2A.IFF

- Nimi: Turkey
- Maasto: TURKEY
- Pelaajan PART id: 1

### Tehtävätekstit (MSGS)

1. `0` Learjet Intercept
2. `1` return to base

### Reitti (pelaajan route-blokki, nav_plan)

1. Learjet Intercept – (-31.1, 30.5 km, alt 786 m)
2. return to base – (30.3, -43.1 km, alt 867 m)

### Alueet (AREA)

- 0 `Wildcat Base` (30.5, -43.9 km, alt 562 m) r=6096 m
- 1 `TWP Base` (-31.1, 30.5 km, alt 177 m) r=3048 m
- 2 `.` (0.0, 0.0 km, alt 3048 m) r=15240 m

### Osat (PART)

| id | malli | puoli | cast | alussa | start | AI | tuhottu | reitti |
|---|---|---|---|---|---|---|---|---|
| 3 | RWYEXT27 | 0 | NULL | mukana | – | – | – | – |
| 2 | RWYEXT18 | 0 | NULL | mukana | – | – | – | – |
| 4 | WCB78 | 0 | STRIBASE | mukana | – | 1 | – | – |
| 5 | HANGB22 | 0 | NULL | mukana | – | – | – | – |
| 6 | HANGB22 | 0 | NULL | mukana | – | – | – | – |
| 7 | HANGB22 | 0 | NULL | mukana | – | – | – | – |
| 8 | HANGB22 | 0 | NULL | mukana | – | – | – | – |
| 9 | TOWB24 | 0 | NULL | mukana | – | – | – | – |
| 10 | RDRSTL2 | 0 | NULL | mukana | – | – | – | – |
| 1 | F-16DES | 0 | PLAYER | mukana | – | – | – | 0 |
| 11 | LEARJET | 1 | LEARJET | mukana | – | 5 | 6 | – |
| 0 | F-16DES | 1 | JANET | mukana | 3 | 4 | – | – |
| 12 | SU27 | 1 | TWPGOON | mukana | – | 7 | – | – |
| 13 | SU27 | 1 | TWPGOONR | mukana | – | 7 | – | – |
| 14 | MIG29 | 1 | TWPGOON | mukana | – | 7 | – | – |
| 15 | MIG29 | 1 | TWPGOONR | mukana | – | 7 | – | – |

### Kohtaukset (SCNE)

- kohtaus 0: alue `?`, sisääntulo-blokit [], osat [1, 4]
- kohtaus 1: alue `Wildcat Base`, sisääntulo-blokit [], osat []
- kohtaus 2: alue `TWP Base`, sisääntulo-blokit [], osat [11, 0, 3, 12, 13]
- kohtaus 3: alue `.`, sisääntulo-blokit [], osat [14, 15]

### Skriptiblokit (PROG)

Tilakoneblokit ajetaan uudelleen joka skriptitikillä (0.5 s). `ab n` = radioviesti n blokin omistajalta.

#### Blokki 0 – reitti: F-16DES id=1

```
  0: a1 01  nouse ilmaan
  1: a6 03  lennä SPOT 3 (-31.1, 30.5 km, alt 786 m)
  2: ab 00  RADIO Airhead (PLAYER #0): "No way."
  3: a5 02  lennä SPOT 2 (30.3, -43.1 km, alt 867 m)
  4: ab 01  RADIO Airhead (PLAYER #1): "Yes siree."
  5: a2 02  laskeudu SPOT 2 (30.3, -43.1 km, alt 867 m)
  6: 09 01  
```

#### Blokki 1 – AI: WCB78 id=4

```
  0: 45 03  push lippu 3
  1: 48 42  jos tosi -> B
  2: 45 02  push lippu 2
  3: 49 41  jos epätosi -> A
  4: ab 15  RADIO Strike Base (STRIBASE #21): "Mission failed. Abort and return to base."
  5: 55 03  var 3 += 1
  6: 08 41  label A:
  7: 45 01  push lippu 1
  8: 49 42  jos epätosi -> B
  9: ab 14  RADIO Strike Base (STRIBASE #20): "Mission accomplished. Return to base."
 10: 55 03  var 3 += 1
 11: 08 42  label B:
```

#### Blokki 2 – tehtävänlaajuinen (ajetaan joka tikki)

```
  0: 11 02  push var 2
  1: 14 07  var 7 = pop
  2: 11 01  push var 1
  3: 14 00  var 0 = pop
  4: 2e 1e  parametri 2e 30
  5: 2e 64  parametri 2e 100
  6: 14 01  var 1 = pop
```

#### Blokki 3 – start: F-16DES id=0

```
  0: b8 ff  
  1: b6 ff  
```

#### Blokki 4 – AI: F-16DES id=0

```
  0: 45 05  push lippu 5
  1: 48 41  jos tosi -> A
  2: a7 0b  HYÖKKÄÄ LEARJET id=11 (LEARJET)
  3: 01 00  -- tikin loppu (yield)
  4: 08 41  label A:
  5: 45 04  push lippu 4
  6: 48 42  jos tosi -> B
  7: ab 0d  RADIO Vixen (JANET #13): "One for the history books."
  8: 52 04  aseta lippu 4
  9: 08 42  label B:
 10: aa 01  seuraa F-16DES id=1 (PLAYER)
```

#### Blokki 5 – AI: LEARJET id=11

```
  0: a0 03  odota 3 s
  1: 46 41  jos toiminto kesken -> A
  2: 94 0b  
  3: 08 41  label A:
```

#### Blokki 6 – tuhottu: LEARJET id=11

```
  0: 80 02  
  1: 52 05  aseta lippu 5
  2: 52 01  aseta lippu 1
```

#### Blokki 7 – AI: SU27 id=12; AI: SU27 id=13; AI: MIG29 id=14; AI: MIG29 id=15

```
  0: a7 01  HYÖKKÄÄ F-16DES id=1 (PLAYER)
```
