# S3XY Slim Panel – prototyp C2 (lösa kåpor med försänkta S 3 X Y)

## Filer att skriva ut (stl/)
| Fil | Vad | Utskrift |
|---|---|---|
| `S3XY_C2_test_top.stl` / `_test_bottom.stl` / `_test_caps.stl` | **Testprototyp:** 2 knappar (S, 3) + C3, 100 x 28 mm | börja med denna |
| `S3XY_C2_top.stl` / `_bottom.stl` / `_caps.stl` | Hela panelen, 4 knappar, 203,5 x 28 mm | |

- **Kåpor:** flänsen nedåt mot plattan, toppen uppåt. Inget stöd.
- **Ovandel:** ovansidan nedåt. Stöd bara under monteringsflikarna (hela panelen).
- **Bottendel:** undersidan nedåt. Inget stöd.
- PETG, 0,4 mm, 0,16–0,20 lager, 3 väggar. Skriv gärna kåporna med 0,12–0,16 lager för snyggare välvning.

## Montering
1. Brytarna snäpps i hållarna i bottendelen (benen fram/bak), C3:an i vaggan med USB mot bakkanten. Löd och lägg kablarna i kanalen.
2. Vänd ovandelen upp-och-ned och lägg i kåporna inifrån. Flänsen håller dem kvar, så de kan inte ramla ut uppåt.
3. Sänk ovandelen rakt ned över bottendelen (spåret under USB-hålet går över kontakten). Krokarna snäpper i.
4. Skruva underifrån med M2x6 (4 st i hela panelen, 2 st i testmodellen).

## Mekanik
- Kåpans undersida trycker direkt på brytaren: 0,15 mm luft i vila, klick efter 0,4 mm, stopp efter 0,55 mm (klossarna i bottendelen tar emot kåpan).
- Brytaren lyfts därför till z = 4,11 (förut 3,8). Snäppväggarna går upp i ett urtag i kåpans undersida.
- Kåpan sticker upp 3,5 mm över panelen + 0,8 mm välvning. Tecknen är försänkta 0,8 mm.
- Kåpans hål i ovandelen har 0,3 mm spel (`cap_clear`). Kärvar den: 0,4. Glappar den: 0,2.

## Ändringar mot V1
- Ficka 6,35 x 6,35 mm (V3-testets ficka var bara 5,5 mm i ena ledden).
- Brytarna är vridna 90° på bottenplattan (`sw_rot = 90`): benen pekar fram/bak mot kabelkanalen. Knappytorna är oförändrade.
- Brytaren hålls av två snäppväggar med 0,4 mm låsklack över kroppens kant. Lossas genom att bända ut väggarna. Inget lim.
- Benslitsar genom bottendelen och 1,8 mm luft under brytaren för direktlödda kablar.
- Överslagsstoppen är kraftiga klossar (3x3 mm topp, 5x5 mm fot) i stället för Ø2,5-pinnar. Höjden räknas fram ur hävarmen så att stoppet tar 0,15 mm efter klick.
- Trycktapp Ø3, 1,31 mm lång, 0,15 mm luft till brytaren (V2.1, efter Johans mätning: kropp 3,25, total 4,54, intryckt 4,29).
- V2.1: kraftigare snäpplås (krok 8 x 1,4 x 4,5 mm, 0,55 mm överlapp, urtag 0,9 mm) och kraftigare brytarsnäpp (vägg 1,2 mm, klack 0,5 mm).
- Snäpplås + skruvar. Krokar bak vid varje knapp, fram vid skruvarna och på gavlarna.
- V2.2: C3 uppmätt 18,2 x 22,9 mm, USB sticker ut 1,8 mm. Djup 28 mm, 1,5 mm luft bakom kortet. Spår under USB-hålet så att ovandelen kan sänkas rakt ned över kontakten; spåret fylls av en klack på bottendelen.
- Djup 27 mm (spec 20) eftersom C3:an ligger med USB ut genom bakkanten. Mittskruven har flyttats till två torn bakom kortets sidor.
- Monteringsflikar som V1 (3 mm höga, 5,75 mm per sida). Ovandelen behöver stöd under flikarna.

## Mät och verifiera (parametrar markerade (MÄT) i filen)
| Parameter | Värde nu | Påverkar |
|---|---|---|
| `sw_body_h` brytarkroppens höjd | 3,25 (uppmätt) | låsklackens höjd |
| `sw_h` total höjd inkl. tapp | 4,54 (uppmätt) | tappens luft |
| `sw_plunger_d` tappens diameter | 3,5 | (trycktappen är Ø3) |
| `sw_travel` slag till klick | 0,25 (uppmätt) | stopphöjd |
| `sw_leg_x` / `sw_leg_y` benavstånd | 6,5 / 4,5 | benslitsar |
| `sw_leg_len` benlängd | 3,5 | sticker benen genom bottnen? |
| `act_gap` luft tapp–brytare | 0,15 | klickar den inte: 0,05. Intryckt i vila: 0,3 |
| `pcb_t` C3 korttjocklek | 1,0 | USB-höjd, nedhållning |
| `usb_comp_h` USB-C-uttagets höjd | 3,2 | USB-hålets läge |

Utskrift: Bambu P2S, 0,4 mm, 0,16–0,20 lager, 3 väggar. PETG för test, ASA för slutversion.
Ovandelen ligger med knappytan nedåt, bottendelen med undersidan nedåt.
