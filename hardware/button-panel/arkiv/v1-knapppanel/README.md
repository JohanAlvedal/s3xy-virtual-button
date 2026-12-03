# 3D-printfiler v1 – S3XY knapppanel

Parametriska OpenSCAD-filer + färdiga STL. Ändra värdena överst i .scad-filerna
(eller via Customizer i OpenSCAD) och exportera om.

| Del | Fil | Yttermått |
|---|---|---|
| Knapppanel, skal | stl/knapppanel_shell.stl | 101 x 35 x 13 mm |
| Knapppanel, bottenlock | stl/knapppanel_lid.stl | 101 x 35 x 2.5 mm (+2 mm styrkant) |
| Elektroniklåda | stl/elektroniklada_box.stl | 32 x 22 x 9.4 mm |
| Elektroniklåda, lock | stl/elektroniklada_lid.stl | 32 x 22 x 1.4 mm |

## Utskrift
- PETG eller ASA rekommenderas (PLA mjuknar i en varm bil).
- Skalet är redan vänt med ovansidan mot plattan. Inget stöd behövs.
- 0.2 mm lager, 3–4 perimetrar, 0.4 mm munstycke.

## Montering
- 4 st M3x10 självgängande (eller M3-insatser: sätt `screw_hole = 4.0`).
- Mikrobrytarna (6x6x5) läggs i fickorna i locket, benen böjs ut i spåren och
  löds mot kablarna. En droppe lim håller brytaren på plats.
- Kabeln läggs i U-spåret i bakkanten och kläms av locket.
- Elektroniklådan: kortet ligger på fyra klossar, USB-C mot hålet. Locket är
  friktionspassning; en droppe lim om det sitter löst. Buntband i spåren vid
  kabelhålet ger dragavlastning.

## Gissningar att kontrollera (G i filerna)
- Knappstorlek 15 mm, c/c 22 mm, 4 i rad (2x2 går: `btn_cols=2, btn_rows=2`).
- Brytarhöjd 5 mm inkl. knapp. Tappen har 0.3 mm luft (`press_gap`).
- Flexknappens styvhet: `hinge_t` (tunnare = mjukare) och `hinge_len`.
- Kabelstrumpa 6 mm (panel) / 5 mm (låda).
- ESP32-C3 Super Mini 22.6 x 18 x 1.0 mm, USB-C 3.4 mm högt. Mät ditt kort.
