# S3XY Slim Panel V1 – hardware

## Senaste: S3XY panel C2 (prototyp)

Aktuell design ligger i [button-panel/S3XY_panel_V2/](button-panel/S3XY_panel_V2/): lösa kåpor med försänkta S/3/X/Y, ESP32-C3 Super Mini inne i panelen (USB-C ut på bakre långsidan), allt monterat i bottendelen och överdelen snäppt + skruvad (M2). Testmodell med 2 knappar och hel panel med 4 knappar. Se [README](button-panel/S3XY_panel_V2/README.md) för utskrift och montering.

Tidigare iterationer finns i [button-panel/arkiv/](button-panel/arkiv/). V1 nedan är originalet.

Experimental DIY four-button panel for Tesla Model Y Juniper with S3XY Commander Gen 2. The firmware on branch `experiment/nimble-two-buttons` tries two independent virtual buttons (GPIO4 and GPIO5); this is not yet verified with a Commander.

## Printable panel

- [Parametric OpenSCAD source](button-panel/S3XY_panel_V1.scad)
- [Top STL](button-panel/stl/S3XY_top_V1.stl)
- [Bottom STL](button-panel/stl/S3XY_bottom_V1.stl)

All dimensions are millimetres. The existing V1 CAD uses a simplified mounting arrangement; it is not an exact reproduction of the original console attachment.

| Parameter | V1 CAD |
|---|---:|
| Nominal body width | 192 |
| Total width including end tabs | 203.5 |
| Depth | 20 |
| Assembly height | 11 |
| Wall | 1.8 |
| Roof / spring tongue | 1.2 |
| Nominal button width × length | 24 × 12 |
| Slit | 0.65 |
| Button centre X positions | -69, -23, 23, 69 |
| Switch pocket width | 6.35 |
| Switch nominal height | 5 |
| Switch support base Z | 3.8 |
| Bottom plate thickness | 2 |
| Screw locations X | -89, -46, 0, 46, 89 |
| Top pilot hole diameter | 1.7 |
| Bottom clearance hole diameter | 2.3 |
| Bottom counterbore diameter | 4.2 |

Four integral cantilever tongues are slit on three sides and attached at their rear edges. Each has an underside actuator. The bottom part has support rails, side retainers and overtravel stops; the switches are not positively locked vertically in V1. Check that the assembled housing actually retains them, and revise if required. Verify free travel, actuation gap, solder-leg clearance, fatigue resistance and screw length before use. Do not assume that the nominal switch dimensions guarantee fit.

Open the SCAD file in OpenSCAD, select `part = "top"`, `"bottom"` or `"assembly"`. Render (F6) and export STL for each printable part. The top export is oriented face down; the bottom exports outside face down. Existing STLs are the earlier V1 prototype. No new geometry or physical fit test is included in this commit.

## Bill of materials and wiring

- Four normally open momentary tactile switches, nominal 6 × 6 × 5 mm, four solder legs; check actual pin pairs and plunger height with a meter and calipers. Amazon reference ASIN B0FP56X7TX (not a verified datasheet).
- ESP32-C3 Super Mini (intended board, nominal 22.5 × 18 mm; confirm actual revision and dimensions).
- Five flexible 28–30 AWG wires, approximately 50–70 cm, 3 mm braided sleeve, heat shrink and strain relief.
- Five suitable M2 screws for panel; select length after measuring printed parts.
- USB 5 V supply via board USB-C port; no external voltage on GPIO.

| Signal | Intended C3 GPIO | Wire colour |
|---|---|---|
| Button 1 | GPIO4 | Red |
| Button 2 | GPIO5 | Yellow |
| Button 3 | GPIO6 | Green |
| Button 4 | GPIO7 | Blue |
| Common ground | GND | Black |

```text
GPIO4 ---- SW1 (NO) ----+
GPIO5 ---- SW2 (NO) ----+
GPIO6 ---- SW3 (NO) ----+---- GND
GPIO7 ---- SW4 (NO) ----+
```

Configure GPIO as INPUT_PULLUP (active LOW). Verify the exact board pinout; GPIO4–7 may also be used for external JTAG on C3. The current experimental firmware uses GPIO4 only and retains the original esp32dev PlatformIO target; C3 build configuration and four-input support still need verification. Solder one contact from each electrically distinct switch terminal pair, not two permanently connected legs. Keep solder joints insulated and provide mechanical strain relief; do not pull on bare solder joints. For longer/noisy wiring, consider external pull-ups and filtering after testing.

## Separate electronics enclosure (proposed, not yet modelled)

- Approximately 45 × 28 × 14 mm external dimensions.
- 1.6–2 mm walls, USB-C access, 4 × 6 mm cable exit.
- Simple 10–14 mm wide screw-down clamp with M2 screws, gripping the sleeved bundle without crushing individual wires; ensure sleeve is secured to the bundle with heat shrink or equivalent.
- Keep antenna clear of metal, route wires away from antenna, avoid sharp edges and moving console covers. Confirm board dimensions and connector clearance before making CAD.

## Print and test

Bambu Lab P2S, 0.4 mm nozzle, 0.16–0.20 mm layer height, three walls where geometry permits. PETG for prototype; ASA is a candidate for final hot-car use. Validate material fatigue and temperature performance; print a one-button coupon before committing to the full panel. Test fit without permanent vehicle modification. Use only harmless assigned actions while parked.

## Firmware integration

See [root README](../README.md) for BLE-on-demand test instructions. The intended four buttons each support single, double and long press (12 functions), but this is not yet demonstrated. First validate one button, direct serial double-click, gesture recognition, reconnect latency and bonding. Then investigate two independent BLE identities before scaling to four. Do not assume multiple advertising instances alone solve independent identity/bonding. Keep master unchanged during experimental work.

## Reference geometry

The earlier reference file was named S3XY Center Console.3mf (reported envelope 203.5 × 33 × 28.55 mm). It is not included here; V1 SCAD is a self-contained simplified model. Confirm fit against the actual car and reference file before finalising.
