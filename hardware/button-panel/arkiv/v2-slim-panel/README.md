# S3XY Slim Panel V2 + ESP32-kapsling V2

Byggd från Johans specifikation 2026-11-30. Alla mått preliminära.
Infästningen följer V1 i repot (grenen `experiment/ble-on-demand`, `hardware/button-panel/S3XY_panel_V1.scad`):
kropp 192 mm, ändflikar 5,75 mm x 3 mm höga i båda ändar → total bredd 203,5 mm, skruvar på X = -89, -46, 0, 46, 89.
V1 är själv en förenklad version av originalets infästning; `S3XY Center Console.3mf` finns inte i repot.

## Skriv ut i den här ordningen
1. **Testmodell** (58 x 20 x 11 mm): `stl/s3xy_slim_v2_test_top.stl` + `stl/s3xy_slim_v2_test_bottom.stl`.
   En knapp, en switchficka, två M2-skruvar. Samma geometri som hela panelen.
2. Justera i `s3xy_slim_panel_v2.scad` (se nedan) och exportera om.
3. Hela panelen: `stl/s3xy_slim_v2_top.stl` + `stl/s3xy_slim_v2_bottom.stl` (203,5 x 20 x 11 mm inkl. ändflikar, kropp 192 mm).
4. Kapslingen: `stl/esp32_kapsling_v2_box.stl`, `_lid.stl`, `_clamp.stl` (45 x 28 x 14 mm).

Bambu P2S, 0,4 mm, 0,16–0,20 mm lager, 3 väggar. PETG för test, ASA för slutversion.
Ovandelen ligger redan upp-och-ned (knappytan mot plattan). Testmodellen behöver inget stöd.
Hela ovandelen behöver stöd **endast under de två ändflikarna** (de sticker ut 5,75 mm i utskriftsläget). Måla stöd bara där i Bambu Studio.

## Panel – konstruktion
- Knappyta 24 x 12 mm, slits 0,65 mm, bladfjäder på vänster kortsida.
- Fjäderzon 5 mm lång, tunnad till 1,2 mm underifrån med rundade kanter. Slitsarna slutar i Ø1,3 mm hål mot sprickbildning.
- Under varje knapp: stoppring (Ø7,5) med försänkt tryckyta. Ytan når switchen efter 0,3 mm, ringen tar stopp mot switchhållaren efter 0,7 mm. Switchen kan alltså inte tryckas för långt.
- Bottenlock 1,8 mm, 5 st M2 (försänkta underifrån, inga skruvar syns ovanifrån). M2x8 självgängande.
- Switchhållare: ficka 6,35 mm, switchen skjuts in underifrån mot en stoppkant. Friktionsribbor håller den, benen går genom lock och böjs ut i ett urtag på undersidan. Inget lim.
- Kabelkanal 3 x 0,8 mm på undersidan längs framkanten, förbinder alla switchfickor.
- Kabelstrumpan (3 mm) går in i bakkanten nära vänster ände och flätas runt tre pinnar (sicksack) som dragavlastning. Ledarna går sedan ned genom ett hål till kanalen.

## Parametrar att justera efter testutskrift
| Känns... | Ändra |
|---|---|
| för hård | `hinge_len` upp (5 → 7) eller `spring_t` ned (1,2 → 1,0) |
| för mjuk / sladdrig | `spring_t` upp eller `hinge_len` ned |
| switchen klickar inte | `press_gap` ned (0,3 → 0,1) |
| slitsen växer igen | `slit_w` upp (0,65 → 0,8) |
| switchen sitter löst/trångt | `sw_pocket`, `crush_rib` |
| för kort slag före stopp | `overtravel` upp |

## ESP32-kapsling
- Kortet ligger på klossar under kortändarna (fritt för lödpunkter), styrs av skenor längs långsidorna och ett anslag bak. USB-C mot hålet; plastdelen på kontakten går in i ett 0,8 mm urtag i väggen.
- Lock med 4 st M2x6, tryckklackar håller kortet. Lossa locket för service.
- Kabelutgång 6 x 4 mm i änden mitt emot USB. Klämbygel 12 mm bred, 2 st M2x6, klämmer strumpan 0,5 mm.
- Ca 9 mm fritt mellan kortets antennände och klämbygeln.
- De främre skruvtornen sitter bakom kortet, eftersom 28 mm bredd inte ger plats för hörntorn bredvid ett 18 mm brett kort.

## Gissningar att verifiera
Switchens kroppshöjd 3,5 mm, tappdiameter 3,5 mm, slag 0,25 mm. Kortets tjocklek 1,0 mm och USB-C-höjd 3,4 mm. Knappdelning 46 mm.
