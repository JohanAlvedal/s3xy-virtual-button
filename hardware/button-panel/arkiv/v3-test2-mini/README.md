# S3XY testmodell V4: två knappar + inbyggd ESP32-C3 Super Mini

Bygger på Johans `S3XY_test_bottom_V3.stl`. Switchhållarna, överslagsstoppen och skruvhålen
(Ø2,3 med Ø4,2 x 0,95 försänkning) är mätta ur V3-STL:en och kopierade exakt, en per knapp.
Ovandelen följer V1/V3-stilen: tak/tunga 1,2 mm, slits 0,65, gångjärn längs bakkanten, M2-pilothål Ø1,7.

| | |
|---|---|
| Yttermått | 125,8 x 23 x 11 mm |
| Knappar | 2 st, 24 x 12 mm, c/c 46 mm (samma som hela panelen) |
| Skruvar | 3 st M2 på X = -46, 0, 46 |
| Minin | ligger i högra änden, USB-C ut genom gaveln |

## Ändringar jämfört med V3
- **Djupet är 23 mm i stället för 20.** Minin är 18 mm bred och får inte plats innanför väggarna på en 20 mm-panel. De 3 mm är tillagda baktill, så knapparnas och switcharnas läge mot framkanten är oförändrat.
- **Trycktappen är 0,9 mm lång med 0,1 mm luft.** V3-stoppen sitter vid tungans fria kant och tar emot efter ca 0,39 mm slag vid tappen, så luften måste vara liten för att switchen ska hinna klicka. Ändra `act_gap` om det inte klickar (0,1 → 0) eller om switchen är intryckt i vila (0,1 → 0,2).

## Minins hållare
- Kortet ligger på två klossar under kortändarna (1,5 mm luft för lödpunkter).
- Väggarna styr i sidled (0,4 mm spel per sida), ett anslag håller antennänden och USB-uttaget ligger mot gaveln.
- Två klackar i taket trycker ned kortet vid antennänden när ovandelen skruvas fast.
- USB-C-hålet har ett 1 mm urtag utvändigt för kontaktens plastdel.

## Utskrift
Ovandelen ligger redan upp-och-ned, botten med undersidan nedåt. Inget stöd. PETG, 0,4 mm, 0,16–0,20 lager, 3 väggar.

## Gissningar att verifiera
Kortets tjocklek 1,0 mm, USB-C-uttagets höjd 3,2 mm, switchens höjd 5 mm från V3:s stödkloss (z 3,8).
