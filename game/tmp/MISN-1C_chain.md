# MISN-1C – tapahtumaketju

Generoitu `tools/mission_chain.gd`:llä pelin omasta datasta. Sisältää alkuperäistä tekstiä: älä jaa.

## 1. Kampanja (GAMEFLOW)

Kampanjan tehtävänumero: **2** (`0c 2`).

### Vaihe 2 (stage id 2)

Saapumisefektit:
- `1a 0` op 1a 0
- `24 0` op 24 0
- `0d 2` next stage = 2
- `0a 40` IF flag set 40
-   `22 14` op 22 14
-   `22 30` op 22 30
-   `20 2` IF mission succeeded 2
-     `22 13` op 22 13
-     `06 60` set flag 60
-   `1e 0` ELSE
-     `07 60` clear flag 60
-   `1f 0` ENDIF
- `1e 0` ELSE
-   `22 18` op 22 18
- `1f 0` ENDIF
- `01 20` base screen 20

Ruutu 20, sprite 29:
- `01 29` base screen 29

Ruutu 20, sprite 12 (vaatii lippu 40=0):
- `0c 2` select mission 2
- `00 23` conversation 23
- `16 5` FLY selected mission
-   `06 40` set flag 40

Ruutu 20, sprite 18 (vaatii lippu 40=1):
- `08 13` establishing shot 13
- `08 3` establishing shot 3
- `0d 3` next stage = 3
- `0f 0` go to next stage

Ruutu 29, sprite 20:
- `01 20` base screen 20

Ruutu 29, sprite 28 (vaatii lippu 40=0, lippu 108=0):
- `00 24` conversation 24

Ruutu 29, sprite 21 (vaatii lippu 40=0, lippu 72=0, lippu 108=0):
- `20 1` IF mission succeeded 1
-   `00 20` conversation 20
- `1e 0` ELSE
-   `00 22` conversation 22
- `1f 0` ENDIF
- `06 108` set flag 108

Ruutu 29, sprite 21 (vaatii lippu 40=0, lippu 72=1, lippu 108=0):
- `20 1` IF mission succeeded 1
-   `00 19` conversation 19
- `1e 0` ELSE
-   `00 21` conversation 21
- `1f 0` ENDIF
- `06 108` set flag 108

Ruutu 29, sprite 21 (vaatii lippu 40=1, lippu 60=1):
- `20 0` IF mission succeeded 0
-   `00 25` conversation 25
- `1e 0` ELSE
-   `00 26` conversation 26
- `1f 0` ENDIF

Ruutu 29, sprite 21 (vaatii lippu 40=1, lippu 60=0):
- `20 0` IF mission succeeded 0
-   `00 27` conversation 27
- `1e 0` ELSE
-   `00 28` conversation 28
- `1f 0` ENDIF

Ruutu 29, sprite 104:
- `10 0` save

Ruutu 29, sprite 103:
- `11 0` load

Ruutu 29, sprite 128:
- `19 0` ledger 0

Ruutu 29, sprite 112:
- `13 0` kill board 0

### Keskustelut


#### Keskustelu 23

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | stern | 2ST086.VOC | All right, $S.  We're using your plan. |
| 2 | stern | 2ST087.VOC | Early this morning, Tex and I took out the ground defenses at a nearby base. |
| 3 | stern | 2ST088.VOC | Afterwards, Gwen landed a C-130 carrying Janet and a team of commandos... |
| 4 | stern | 2ST089.VOC | ...to collect our payment. |
| 5 | stern | 2ST090.VOC | Unfortunately, the local forces regrouped... |
| 6 | stern | 2ST091.VOC | ...faster than we expected. |
| 7 | stern | 2ST092.VOC | Rebel fighters are on their way to intercept the transport. |
| 8 | stern | 2ST093.VOC | You and I are going to intercept them first. |
| 9 | stern | 2ST094.VOC | If we move fast, we should be able to catch their patrols... |
| 10 | stern | 2ST095.VOC | ...just north of the runway.  We'll bring them down... |
| 11 | stern | 2ST096.VOC | ...and then rendezvous with Gwen at the enemy base and escort her home. |
| 12 | stern | 2ST097.VOC | Suit up.  We leave immediately. |

#### Keskustelu 24

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | janet | 3JA081.VOC | What's the matter, flyboy? |
| 2 | janet | 3JA082.VOC | A little bit of a surprise in the air shake you up? |
| 3 | air | 2AI640.VOC | Shake me up?  Not a chance! |
| 4 | air | 2AI641.VOC | I just don't go for these unstable situations. |
| 5 | janet | 3JA083.VOC | You're telling me! |
| 6 | janet | 3JA084.VOC | And now Stern's ready to pack up and leave without our money. |
| 7 | janet | 3JA085.VOC | I don't know about you, but I don't do charity work. |
| 8 | air | 2AI642.VOC | We may not be getting a check... |
| 9 | air | 2AI643.VOC | ...but I'm sure we can find some suitable compensation. |

#### Keskustelu 20

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | air | 2AI660.VOC | What's the deal, Commander? |
| 2 | air | 2AI661.VOC | Those planes that jumped us looked like government Mirages. |
| 3 | air | 2AI662.VOC | Why are we being attacked by the people we're working for? |
| 4 | stern | 2ST176.VOC | There's been a major coup, $S. |
| 5 | stern | 2ST177.VOC | A sizable rightist faction of the Mauritanian government has joined the rebels... |
| 6 | stern | 2ST178.VOC | ...and they don't want any outside interference... |
| 7 | stern | 2ST179.VOC | ...especially from us. |
| 8 | air | 2AI663.VOC | So why don't we just take our money... |
| 9 | air | 2AI664.VOC | ...and leave them to their war? |
| 10 | stern | 2ST180.VOC | That's the problem. |
| 11 | stern | 2ST181.VOC | The isolationist groups have seized several key government properties... |
| 12 | stern | 2ST182.VOC | ...including the banks holding our escrow payment. |
| 13 | stern | 2ST183.VOC | We've got to cut our losses and leave... |
| 14 | stern | 2ST184.VOC | ...before they come after us. |
| 15 | air | 2AI665.VOC | So we bombed that base for nothing? |
| 16 | janet | 3JA086.VOC | And we wasted ordnance on that outpost, too. |
| 17 | janet | 3JA087.VOC | I think leaving without our money is a bad idea, Stern... |
| 18 | janet | 3JA088.VOC | ...and letting them get away with this is an even worse one. |
| 19 | stern | 2ST185.VOC | We don't deal in revenge, Janet. |
| 20 | stern | 2ST186.VOC | ...and nothing we could do would get that money back. |
| 21 | air | 2AI666.VOC | We can't get it back... |
| 22 | air | 2AI667.VOC | ...but we might be able to make a trade... |

#### Keskustelu 22

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | stern | 2ST201.VOC | $C, get packed to leave. |
| 2 | stern | 2ST202.VOC | Our stay in Mauritania is over. |
| 3 | air | 2AI676.VOC | What's going on, Commander? |
| 4 | stern | 2ST203.VOC | There's been a major coup, I'm afraid. |
| 5 | stern | 2ST204.VOC | A sizable rightist faction of the Mauritanian government has joined the rebels... |
| 6 | stern | 2ST205.VOC | ...and they don't want any outside interference... |
| 7 | stern | 2ST206.VOC | ...especially from us. |
| 8 | air | 2AI663.VOC | So why don't we just take our money... |
| 9 | air | 2AI664.VOC | ...and leave them to their war? |
| 10 | stern | 2ST207.VOC | That's the problem. |
| 11 | stern | 2ST208.VOC | The isolationist groups have seized several key government properties... |
| 12 | stern | 2ST209.VOC | ...including the banks holding our escrow payment. |
| 13 | stern | 2ST210.VOC | We've got to cut our losses and leave... |
| 14 | stern | 2ST211.VOC | ...before they come after us. |
| 15 | air | 2AI679.VOC | So we went after that base for nothing? |
| 16 | janet | 3JA086.VOC | And we wasted ordnance on that outpost, too. |
| 17 | janet | 3JA087.VOC | I think leaving without our money is a bad idea, Stern... |
| 18 | janet | 3JA088.VOC | ...and letting them get away with this is an even worse one. |
| 19 | stern | 2ST212.VOC | We don't deal in revenge, Janet... |
| 20 | stern | 2ST213.VOC | ...and nothing we could do would get that money back. |
| 21 | air | 2AI666.VOC | We can't get it back... |
| 22 | air | 2AI667.VOC | ...but we might be able to make a trade... |

#### Keskustelu 19

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | air | 2AI660.VOC | What's the deal, Commander? |
| 2 | air | 2AI661.VOC | Those planes that jumped us looked like government Mirages. |
| 3 | air | 2AI662.VOC | Why are we being attacked by the people we're working for? |
| 4 | stern | 2ST164.VOC | There's been a major coup, $S. |
| 5 | stern | 2ST165.VOC | A sizable rightist faction of the Mauritanian government has joined the rebels... |
| 6 | stern | 2ST166.VOC | ...and they don't want any outside interference... |
| 7 | stern | 2ST167.VOC | ...especially from us. |
| 8 | air | 2AI663.VOC | So why don't we just take our money... |
| 9 | air | 2AI664.VOC | ...and leave them to their war? |
| 10 | stern | 2ST168.VOC | That's the problem. |
| 11 | stern | 2ST169.VOC | The isolationist groups have seized several key government properties... |
| 12 | stern | 2ST170.VOC | ...including the banks holding our escrow payment. |
| 13 | stern | 2ST171.VOC | We've got to cut our losses and leave... |
| 14 | stern | 2ST172.VOC | ...before they come after us. |
| 15 | air | 2AI665.VOC | So we bombed that base for nothing? |
| 16 | janet | 3JA086.VOC | And we wasted ordnance on that outpost, too. |
| 17 | janet | 3JA087.VOC | I think leaving without our money is a bad idea, Stern... |
| 18 | janet | 3JA088.VOC | ...and letting them get away with this is an even worse one. |
| 19 | stern | 2ST173.VOC | We don't deal in revenge, Janet. |
| 20 | stern | 2ST174.VOC | Besides, we've still got the money from the escort mission... |
| 21 | stern | 2ST175.VOC | ...and nothing we could do would get that money back. |
| 22 | air | 2AI666.VOC | We can't get it back... |
| 23 | air | 2AI667.VOC | ...but we might be able to make a trade... |

#### Keskustelu 21

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | stern | 2ST187.VOC | $C, get packed to leave. |
| 2 | stern | 2ST188.VOC | Our stay in Mauritania is over. |
| 3 | air | 2AI676.VOC | What's going on, Commander? |
| 4 | stern | 2ST189.VOC | There's been a major coup, I'm afraid. |
| 5 | stern | 2ST190.VOC | A sizable rightist faction of the Mauritanian government has joined the rebels... |
| 6 | stern | 2ST191.VOC | ...and they don't want any outside interference... |
| 7 | stern | 2ST192.VOC | ...especially from us. |
| 8 | air | 2AI663.VOC | So why don't we just take our money... |
| 9 | air | 2AI664.VOC | ...and leave them to their war? |
| 10 | stern | 2ST193.VOC | That's the problem. |
| 11 | stern | 2ST194.VOC | The isolationist groups have seized several key government properties... |
| 12 | stern | 2ST195.VOC | ...including the banks holding our escrow payment. |
| 13 | stern | 2ST196.VOC | We've got to cut our losses and leave... |
| 14 | stern | 2ST197.VOC | ...before they come after us. |
| 15 | air | 2AI679.VOC | So we went after that base for nothing? |
| 16 | janet | 3JA086.VOC | And we wasted ordnance on that outpost, too. |
| 17 | janet | 3JA087.VOC | I think leaving without our money is a bad idea, Stern... |
| 18 | janet | 3JA088.VOC | ...and letting them get away with this is an even worse one. |
| 19 | stern | 2ST198.VOC | We don't deal in revenge, Janet. |
| 20 | stern | 2ST199.VOC | Besides, we've still got the money from the escort mission... |
| 21 | stern | 2ST200.VOC | ...and nothing we could do would get that money back. |
| 22 | air | 2AI666.VOC | We can't get it back... |
| 23 | air | 2AI667.VOC | ...but we might be able to make a trade... |

#### Keskustelu 25

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | stern | 2ST028.VOC | Well, $S, thanks to your idea, we got our payment... |
| 2 | stern | 2ST029.VOC | ...and then some.  With those weapons we nabbed... |
| 3 | stern | 2ST030.VOC | ...and our payoff from the escort mission... |
| 4 | stern | 2ST031.VOC | ...we might even make Virgil happy for once. |
| 5 | air | 1AI108.VOC | Not likely, Commander.  Not likely. |
| 6 | stern | 2ST032.VOC | Anyhow, good thinking, son. |
| 7 | stern | 2ST033.VOC | Get yourself on that transport so we can head home. |

#### Keskustelu 26

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | stern | 2ST132.VOC | Well, $S, thanks to your idea, we got our payment... |
| 2 | stern | 2ST133.VOC | ...and then some.  With those weapons we nabbed... |
| 3 | stern | 2ST134.VOC | ...we can even cover for the escort mission. |
| 4 | stern | 2ST135.VOC | We won one where it counted, $C.  Let's head for home. |

#### Keskustelu 27

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | air | 2AI631.VOC | We blew it, Commander. |
| 2 | air | 2AI632.VOC | Hitting that stockpile was a bad idea. |
| 3 | stern | 2ST154.VOC | Don't worry, $N.  At least my people are all right... |
| 4 | stern | 2ST155.VOC | ...and we still have the payoff from that escort mission. |
| 5 | stern | 2ST156.VOC | We'll just have to do a little better next time. |
| 6 | stern | 2ST157.VOC | You'd better get to the truck.  It's time to head home. |

#### Keskustelu 28

| # | puhuja | ääni (VOCLIST) | teksti |
|---|---|---|---|
| 1 | air | 2AI577.VOC | Maybe that raid wasn't such a good idea. |
| 2 | air | 2AI578.VOC | At least Gwen's all right... |
| 3 | air | 2AI579.VOC | ...but nothing else worked out here. |
| 4 | stern | 2ST098.VOC | I'm afraid we failed the Mauritanians... |
| 5 | stern | 2ST099.VOC | ...and I've failed the Wildcats. |
| 6 | stern | 2ST100.VOC | Let's head home. |

## 2. Tehtävä MISN-1C.IFF

- Nimi: MISN-1C
- Maasto: MAURITAN
- Pelaajan PART id: 2

### Tehtävätekstit (MSGS)

1. `0` Intercept enemy fighters
2. `1` Rendezvous with transport.
3. `2` Return to base.
4. `3` Prepare for landing.

### Reitti (pelaajan route-blokki, nav_plan)

1. Intercept enemy fighters – (-29.0, -18.3 km, alt 1372 m)
2. Rendezvous with transport. – (-21.9, -27.7 km, alt 610 m)
3. Return to base. – (-21.5, 38.8 km, alt 1091 m)

### Alueet (AREA)

- 0 `Strike Base` (-21.3, 39.6 km, alt 786 m) r=6096 m
- 1 `Primary Objective` (-21.9, -27.7 km, alt 457 m) r=4572 m
- 2 `Intercept` (-29.0, -18.3 km, alt 610 m) r=3048 m
- 3 `.Last Intercept` (-21.6, -3.0 km, alt 457 m) r=7620 m

### Osat (PART)

| id | malli | puoli | cast | alussa | start | AI | tuhottu | reitti |
|---|---|---|---|---|---|---|---|---|
| 9 | RWYEXT18 | 0 | NULL | mukana | – | – | – | – |
| 8 | RWYEXT18 | 0 | NULL | mukana | – | – | – | – |
| 7 | STRIBASE | 0 | STRIBASE | mukana | – | 3 | – | – |
| 10 | HANGB22 | 0 | NULL | mukana | – | – | – | – |
| 11 | HANGB22 | 0 | NULL | mukana | – | – | – | – |
| 12 | EASTA10 | 0 | NULL | mukana | – | – | – | – |
| 13 | EASTB10 | 0 | NULL | mukana | – | – | – | – |
| 14 | EASTA10 | 0 | NULL | mukana | – | – | – | – |
| 15 | GBU-15G | 0 | NULL | lepää (aktivoidaan 90) | – | – | – | – |
| 16 | GBU-15G | 0 | NULL | lepää (aktivoidaan 90) | – | – | – | – |
| 17 | GBU-15G | 0 | NULL | lepää (aktivoidaan 90) | – | – | – | – |
| 18 | GBU-15G | 0 | NULL | lepää (aktivoidaan 90) | – | – | – | – |
| 19 | GBU-15G | 0 | NULL | lepää (aktivoidaan 90) | – | – | – | – |
| 2 | F-16DES | 0 | PLAYER | mukana | 0 | – | – | 1 |
| 1 | F-16DES | 0 | STERN | mukana | 10 | 11 | – | – |
| 3 | MIG21 | 1 | MIG-21R | mukana | – | 8 | – | – |
| 4 | MIG21 | 0 | MIG-21R | mukana | – | 8 | – | – |
| 0 | C130DES | 0 | C130 | mukana | 4 | 5 | 6 | – |
| 5 | MIRAGE | 1 | MIRAGER | mukana | – | 8 | – | – |
| 6 | MIRAGE | 1 | MIRAGER | mukana | – | 9 | – | – |

### Kohtaukset (SCNE)

- kohtaus 0: alue `?`, sisääntulo-blokit [], osat [2, 7, 1]
- kohtaus 1: alue `Primary Objective`, sisääntulo-blokit [], osat []
- kohtaus 2: alue `Intercept`, sisääntulo-blokit [], osat [3, 4]
- kohtaus 3: alue `Strike Base`, sisääntulo-blokit [], osat []
- kohtaus 4: alue `.Last Intercept`, sisääntulo-blokit [], osat [5, 6]

### Skriptiblokit (PROG)

Tilakoneblokit ajetaan uudelleen joka skriptitikillä (0.5 s). `ab n` = radioviesti n blokin omistajalta.

#### Blokki 0 – start: F-16DES id=2

```
  0: 10 41  push 65
  1: 50 01  var 1 = pop
```

#### Blokki 1 – reitti: F-16DES id=2

```
  0: a1 01  nouse ilmaan
  1: a6 06  lennä SPOT 6 (-29.0, -18.3 km, alt 1372 m)
  2: ab 00  RADIO Airhead (PLAYER #0): "No way."
  3: a5 07  lennä SPOT 7 (-21.9, -27.7 km, alt 610 m)
  4: ab 01  RADIO Airhead (PLAYER #1): "Yes siree."
  5: a5 02  lennä SPOT 2 (-21.5, 38.8 km, alt 1091 m)
  6: ab 02  RADIO Airhead (PLAYER #2): "Blue skies."
  7: a2 02  laskeudu SPOT 2 (-21.5, 38.8 km, alt 1091 m)
  8: 09 01  
  9: ab 03  RADIO Airhead (PLAYER #3): "No too bad."
```

#### Blokki 2 – tehtävänlaajuinen (ajetaan joka tikki)

```
  0: 11 00  push var 0
  1: 14 07  var 7 = pop
  2: 11 03  push var 3
  3: 14 00  var 0 = pop
  4: 10 00  push 0
  5: 14 01  var 1 = pop
```

#### Blokki 3 – AI: STRIBASE id=7

```
  0: 45 05  push lippu 5
  1: 48 42  jos tosi -> B
  2: 45 00  push lippu 0
  3: 49 41  jos epätosi -> A
  4: ab 15  RADIO Strike Base (STRIBASE #21): "Mission failed. Abort and return to base."
  5: 52 05  aseta lippu 5
  6: 01 00  -- tikin loppu (yield)
  7: 08 41  label A:
  8: 45 03  push lippu 3
  9: 49 42  jos epätosi -> B
 10: ab 14  RADIO Strike Base (STRIBASE #20): "Mission accomplished. Return to base."
 11: 52 05  aseta lippu 5
 12: 08 42  label B:
```

#### Blokki 4 – start: C130DES id=0

```
  0: b6 00  
  1: b8 00  
  2: 80 03  
  3: 10 31  push 49
  4: 50 01  var 1 = pop
  5: ab 17  RADIO Phoenix (C130 #23): "Glad you boys could make it!"
```

#### Blokki 5 – AI: C130DES id=0

```
  0: 45 03  push lippu 3
  1: 46 46  jos toiminto kesken -> F
  2: 97 02  push etäisyys (NM, 3D) -> F-16DES id=2 (PLAYER)
  3: 40 05  push(pop >= 5)
  4: 4b 46  jos tosi -> F
  5: 52 03  aseta lippu 3
  6: 08 46  label F:
  7: 11 01  push var 1
  8: 4f 00  goto (pop)
  9: 08 31  label 1:
 10: a1 09  nouse ilmaan
 11: 46 47  jos toiminto kesken -> G
 12: 55 01  var 1 += 1
 13: 10 47  push 71
 14: 4f 00  goto (pop)
 15: 08 32  label 2:
 16: a5 05  lennä SPOT 5 (-21.5, 39.0 km, alt 1091 m)
 17: 09 0d  
 18: 46 47  jos toiminto kesken -> G
 19: 55 01  var 1 += 1
 20: 10 47  push 71
 21: 4f 00  goto (pop)
 22: 08 33  label 3:
 23: a0 05  odota 5 s
 24: 46 47  jos toiminto kesken -> G
 25: 55 01  var 1 += 1
 26: 10 47  push 71
 27: 4f 00  goto (pop)
 28: 08 34  label 4:
 29: a2 05  laskeudu SPOT 5 (-21.5, 39.0 km, alt 1091 m)
 30: 09 04  
 31: 46 47  jos toiminto kesken -> G
 32: 10 36  push 54
 33: 50 01  var 1 = pop
 34: 08 47  label G:
 35: 45 06  push lippu 6
 36: 48 35  jos tosi -> 5
 37: 45 03  push lippu 3
 38: 49 35  jos epätosi -> 5
 39: ab 1b  RADIO Phoenix (C130 #27): "Wildcats, this is Phoenix.  We're home safe."
 40: b9 ff  
 41: 52 06  aseta lippu 6
 42: 52 03  aseta lippu 3
 43: 08 35  label 5:
 44: 01 00  -- tikin loppu (yield)
 45: 08 36  label 6:
 46: 91 00  poista C130DES id=0 (C130)
```

#### Blokki 6 – tuhottu: C130DES id=0

```
  0: 55 00  var 0 += 1
```

#### Blokki 7 – tehtävänlaajuinen (ajetaan joka tikki)

```
  0: 45 07  push lippu 7
  1: 48 41  jos tosi -> A
  2: 90 0f  AKTIVOI GBU-15G id=15 (NULL)
  3: 94 0f  
  4: 94 0a  
  5: 90 10  AKTIVOI GBU-15G id=16 (NULL)
  6: 94 10  
  7: 94 0b  
  8: 90 11  AKTIVOI GBU-15G id=17 (NULL)
  9: 94 11  
 10: 94 0c  
 11: 90 12  AKTIVOI GBU-15G id=18 (NULL)
 12: 94 12  
 13: 94 0d  
 14: 90 13  AKTIVOI GBU-15G id=19 (NULL)
 15: 94 13  
 16: 94 0e  
 17: 52 07  aseta lippu 7
 18: 08 41  label A:
```

#### Blokki 8 – AI: MIG21 id=3; AI: MIG21 id=4; AI: MIRAGE id=5

```
  0: 92 00  push elossa? C130DES id=0 (C130)
  1: 49 41  jos epätosi -> A
  2: a7 00  HYÖKKÄÄ C130DES id=0 (C130)
  3: 46 5a  jos toiminto kesken -> Z
  4: 08 41  label A:
  5: a7 02  HYÖKKÄÄ F-16DES id=2 (PLAYER)
  6: 01 00  -- tikin loppu (yield)
  7: 08 5a  label Z:
```

#### Blokki 9 – AI: MIRAGE id=6

```
  0: 92 05  push elossa? MIRAGE id=5 (MIRAGER)
  1: 49 41  jos epätosi -> A
  2: aa 05  seuraa MIRAGE id=5 (MIRAGER)
  3: 46 5a  jos toiminto kesken -> Z
  4: 08 41  label A:
  5: 92 00  push elossa? C130DES id=0 (C130)
  6: 49 42  jos epätosi -> B
  7: a7 00  HYÖKKÄÄ C130DES id=0 (C130)
  8: 46 5a  jos toiminto kesken -> Z
  9: 08 42  label B:
 10: a7 02  HYÖKKÄÄ F-16DES id=2 (PLAYER)
 11: 01 00  -- tikin loppu (yield)
 12: 08 5a  label Z:
```

#### Blokki 10 – start: F-16DES id=1

```
  0: 10 41  push 65
  1: 50 02  var 2 = pop
  2: b6 ff  
  3: b8 ff  
  4: b5 02  
```

#### Blokki 11 – AI: F-16DES id=1

```
  0: 11 02  push var 2
  1: 4f 00  goto (pop)
  2: 01 00  -- tikin loppu (yield)
  3: 08 41  label A:
  4: a1 01  nouse ilmaan
  5: 46 59  jos toiminto kesken -> Y
  6: 55 02  var 2 += 1
  7: 01 00  -- tikin loppu (yield)
  8: 08 42  label B:
  9: aa 02  seuraa F-16DES id=2 (PLAYER)
 10: 92 03  push elossa? MIG21 id=3 (MIG-21R)
 11: 48 5a  jos tosi -> Z
 12: 92 04  push elossa? MIG21 id=4 (MIG-21R)
 13: 48 5a  jos tosi -> Z
 14: 92 05  push elossa? MIRAGE id=5 (MIRAGER)
 15: 48 5a  jos tosi -> Z
 16: 92 06  push elossa? MIRAGE id=6 (MIRAGER)
 17: 48 5a  jos tosi -> Z
 18: 10 59  push 89
 19: 4f 00  goto (pop)
 20: 01 00  -- tikin loppu (yield)
 21: 08 5a  label Z:
 22: 92 00  push elossa? C130DES id=0 (C130)
 23: 49 58  jos epätosi -> X
 24: a8 00  saattaa C130DES id=0 (C130)
 25: 01 00  -- tikin loppu (yield)
 26: 08 58  label X:
 27: a8 02  saattaa F-16DES id=2 (PLAYER)
 28: 08 59  label Y:
```
