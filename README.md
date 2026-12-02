# Experimental: four virtual buttons on one ESP32 (NimBLE)

This branch tests whether one ESP32-C3 can appear as **several separate S3XY Buttons**. The two-button version worked in the car (2026-12-01); this branch extends it to four buttons and is not yet tested on hardware.

- Each physical button (default GPIO4, GPIO5, GPIO6 and GPIO7, switch to GND, internal pull-ups) is its own virtual button with its own static random BLE address, its own 10-byte ID and its own bond.
- Nothing advertises at boot. A press advertises only that button's identity, waits for connection + notifications + the Commander's B6 request, sends the gesture, waits 250 ms and disconnects. Presses on other buttons during a session are ignored and logged.
- Bonds are kept apart by tagging the Commander's address with the button number inside NimBLE's bond store, so pairing one button does not overwrite another. The IDs are `SABRINASN1` … `SABRINASN4`.
- Gestures: single (300 ms double-click window after release), double, long (700 ms). Debounce 30 ms, connect timeout 15 s (`-DS3XY_TIMEOUT_MS`).
- Change pins with `-DS3XY_BUTTON_PINS=...` in `platformio.ini` (1 to 4 pins, e.g. `4,5` for the two-button build).

Serial Monitor (115200): `1`-`4` choose button for serial commands, `a` 30 s pair/listen window (`p`/`d`/`l` inside it send on the open connection), `p`/`d`/`l` single/double/long, `s` stop, `i` status and addresses, `f` forget the chosen button's bonds, `L` print the log saved in flash, `C` clear it.

The log is also kept in flash (LittleFS, last ~32-64 KB, saved after every press), so a test on plain USB power in the car can be read out later with `L`. A normal upload keeps it; `pio run -t erase` removes it together with the bonds.

Build and flash: `pio run -e esp32c3_supermini -t upload`, then `pio device monitor`. Switching from the Bluedroid firmware changes the BLE address, so remove the old virtual button in the S3XY app and pair again. Coming from the two-button build, buttons 1 and 2 keep their address and bond; only buttons 3 and 4 need pairing (`3` `a`, then `4` `a`, pairing each in the S3XY app while its window is open).

---


# 🟢 S3XY Virtual Button (ESP32)

This is a simple ESP32 sketch that turns your dev board into a virtual *S3XY Button* — a BLE accessory that mimics Enhance Auto’s real button (`ENH_BTN`) device.

You can:
- Pair it with your Tesla Gen 2 S3XY Commander
- Emulate single click, long press, or double click actions
- Add your own automation logic easily in `main.cpp`

> ⚠️ All BLE, pairing, and hex protocol details are abstracted away. You only deal with simple functions like `s3xy_send_single()` — ideal for beginners or tinkerers.

---

## 📦 Why I Made This

One night I got fed up with the S3XY Commander and expensive buttons.  
I wanted automation. Triggers. Scripts. Control.

Instead, I got a blinking LED and manual presses.

So I reverse-engineered it.

In a day.

This repo is the result.

---

## 🔍 What It Does

The official S3XY Button is a BLE peripheral called `ENH_BTN`.  
When paired with the S3XY Commander (an ESP32-based receiver), it uses encrypted GATT notifications to trigger button actions.  

This project:
- Spoofs the button (same name, same UUIDs)
- Pairs securely with your Commander
- Responds to specific write commands
- Sends the correct BLE notify packets on demand

**Also:**  
The real button adds a ~300 ms delay before processing clicks when multiple actions (like double-click or long-press) are configured — likely to wait and see what you're doing.  
This version sends actions **instantly**. No lag. No guessing.

And yes, it’s fully compatible with the gen2 commander. Tested.

## 🔧 Pairing Procedure (Same as Real Button)

> 🆕 **Note:** The virtual button automatically enters pairing mode on power-up.

To pair it:
1. Power up your ESP32 running this sketch
2. It advertises as `ENH_BTN` and waits for a connection
3. On the S3XY Commander, go to the **Buttons menu → Add S3XY Button**
4. It will detect and bond with your ESP32 automatically
5. Once paired, the Commander will start sending encrypted BLE commands to your virtual button

You can now trigger `s3xy_send_single()` to activate accessories — exactly like the real hardware.

---

## 🔐 Security / Protocol Details

The Commander uses BLE Secure Connections with bonding (just like a real accessory would):
- 16-byte encryption key
- No passkey (Just Works pairing)
- Authentication level: `ESP_LE_AUTH_REQ_SC_BOND`
- Key exchange uses `ESP_BLE_ENC_KEY_MASK | ESP_BLE_ID_KEY_MASK`

Once bonded, the Commander can securely read/write to the "ID" characteristic and subscribe to button notifications.

> 📝 "ID" isn't some official name — it's just what I called the `0x3d49` characteristic UUID.  
> The Commander writes to it to interact with the button — sending things like handshake checks, rename commands, and disconnect requests.

This sketch emulates the real button behavior:
- When the Commander writes `0xB6`, it replies with `C7 00 01` (firmware/version check?)
- When it writes `0xA1`, we disconnect (unpair)
- When it writes `A4 XX YY ZZ`, we send a rename response (used for S - E - X - Y button tags?)

All UUIDs and byte patterns were captured and decoded from real ENH_BTN ↔ Commander traffic.

> 🧪 Sniffing BLE traffic was done with nRF Connect + a rooted Android phone + wireshark


## 💡 Usage

Start with the provided `main.cpp` in the `src` folder. It's your playground.

```cpp
s3xy_on_connect(onConnected);       // your own LED blink, sound, etc
s3xy_on_disconnect(onDisconnected);

s3xy_send_single();                 // simulates tap (instant!)
s3xy_send_long();                   // simulates hold
s3xy_send_double();                 // simulates double tap
```
