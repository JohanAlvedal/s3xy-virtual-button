#include <Arduino.h>
#include "FlashLog.h"
#include "S3XYButton.h"

// Each physical button is its own virtual S3XY Button (own BLE address + bond).
// Wiring: GPIO -> normally open switch -> GND, internal pull-ups.
#ifndef S3XY_BUTTON_PINS
#define S3XY_BUTTON_PINS 4, 5, 6, 7
#endif
static const uint8_t PINS[] = {S3XY_BUTTON_PINS};
constexpr uint8_t NUM_BUTTONS = sizeof(PINS) / sizeof(PINS[0]);
static_assert(NUM_BUTTONS >= 1 && NUM_BUTTONS <= S3XY_MAX_IDENTITIES, "1..S3XY_MAX_IDENTITIES buttons");

constexpr uint32_t DEBOUNCE_MS = 30, DOUBLE_MS = 300, LONG_MS = 700;
// How long a press waits for the Commander to connect before it is dropped.
#ifndef S3XY_TIMEOUT_MS
#define S3XY_TIMEOUT_MS 15000
#endif
constexpr uint32_t TIMEOUT_MS = S3XY_TIMEOUT_MS, FLUSH_MS = 250, PAIR_MS = 30000, CLOSE_MS = 500;
// If the Commander does not send B6 on a bonded reconnect, send anyway once the
// link has been encrypted and subscribed for this long.
constexpr uint32_t B6_GRACE_MS = 400;

enum class Mode { Idle, Pair, Gesture, Pending, Flush, Closing };
enum class Action { Single, Double, Long };

struct Button {
  bool raw = false, stable = false, armed = false;
  uint32_t changedAt = 0;
};
static Button buttons[NUM_BUTTONS];

// One BLE session at a time; it belongs to `owner`.
static Mode mode = Mode::Idle;
static Action action = Action::Single;
static uint8_t owner = 0;
static uint8_t serialTarget = 0;
static uint32_t started = 0, phaseAt = 0, pressedAt = 0, releasedAt = 0;
static bool held = false, second = false, waitingSecond = false;
static bool linkReady = false;
static bool sawConnect = false;
static uint32_t linkReadyAt = 0;

static bool elapsed(uint32_t now, uint32_t then, uint32_t ms) {
  return now - then >= ms;
}
static const char* actionName(Action a) {
  return a == Action::Single ? "single" : a == Action::Double ? "double" : "long";
}

static void closeSession() {
  mode = Mode::Closing;
  phaseAt = millis();
  s3xy_disconnect();
}

static bool beginSession(uint8_t button, Mode next) {
  if (!s3xy_select_identity(button)) {
    flog("Could not switch to button %u (BLE busy)", button + 1);
    return false;
  }
  owner = button;
  started = millis();
  linkReady = false;
  sawConnect = false;
  mode = next;
  s3xy_start_advertising();
  flog("Button %u: advertising requested", button + 1);
  return true;
}

static void queueAction(Action a) {
  action = a;
  mode = Mode::Pending;
  flog("Button %u gesture: %s", owner + 1, actionName(a));
}

static void printHelp() {
  Serial.printf("Buttons: %u. Serial: 1-%u = choose button, a = pair window, p/d/l = single/double/long,\n",
                NUM_BUTTONS, NUM_BUTTONS);
  Serial.println("         s = stop, i = status, f = forget bonds of chosen button,");
  Serial.println("         L = show log saved in flash, C = clear saved log");
}

static void onPress(uint8_t b, uint32_t now) {
  if (mode == Mode::Idle) {
    if (!beginSession(b, Mode::Gesture)) return;
    pressedAt = now;
    held = true;
    second = false;
    waitingSecond = false;
  } else if (mode == Mode::Gesture && b == owner && waitingSecond && !elapsed(now, releasedAt, DOUBLE_MS)) {
    second = true;
    waitingSecond = false;
    held = true;
    pressedAt = now;
  } else {
    flog("Button %u press ignored (session for button %u busy)", b + 1, owner + 1);
  }
}

static void onRelease(uint8_t b, uint32_t now) {
  if (mode != Mode::Gesture || b != owner || !held) return;
  held = false;
  if (elapsed(now, pressedAt, LONG_MS)) queueAction(Action::Long);
  else if (second) queueAction(Action::Double);
  else {
    waitingSecond = true;
    releasedAt = now;
  }
}

// Ready to send: notifications enabled and either B6 received, or the link has
// been encrypted + subscribed for B6_GRACE_MS without B6.
static bool sendNow(uint32_t now) {
  bool link = s3xy_ready() && s3xy_encrypted();
  if (!link) {
    linkReady = false;
  sawConnect = false;
    return false;
  }
  if (!linkReady) {
    linkReady = true;
    linkReadyAt = now;
  }
  if (s3xy_initialized()) return true;
  if (elapsed(now, linkReadyAt, B6_GRACE_MS)) {
    flog("No B6 within %lu ms on encrypted link; sending anyway", B6_GRACE_MS);
    return true;
  }
  return false;
}

void setup() {
  Serial.begin(115200);
  uint32_t end = millis() + 1500;
  while (!Serial && millis() < end) delay(10);
  flog_begin();

  for (uint8_t i = 0; i < NUM_BUTTONS; ++i) {
    pinMode(PINS[i], INPUT_PULLUP);
    Button& btn = buttons[i];
    btn.raw = btn.stable = digitalRead(PINS[i]) == LOW;
    btn.armed = !btn.stable;  // a button held at boot does nothing until released
    btn.changedAt = millis();
  }
  s3xy_begin(NUM_BUTTONS, "ENH_BTN");
  s3xy_print_identities();
  printHelp();
}

void loop() {
  s3xy_loop();
  uint32_t now = millis();

  for (uint8_t i = 0; i < NUM_BUTTONS; ++i) {
    Button& btn = buttons[i];
    bool sample = digitalRead(PINS[i]) == LOW;
    if (sample != btn.raw) {
      btn.raw = sample;
      btn.changedAt = now;
    }
    if (btn.raw != btn.stable && elapsed(now, btn.changedAt, DEBOUNCE_MS)) {
      btn.stable = btn.raw;
      if (!btn.stable && !btn.armed) btn.armed = true;
      if (btn.stable && btn.armed) onPress(i, now);
      else if (!btn.stable) onRelease(i, now);
    }
  }

  if (mode == Mode::Gesture) {
    bool ownerRaw = buttons[owner].raw;
    if (held && elapsed(now, pressedAt, LONG_MS)) {
      held = false;
      queueAction(Action::Long);
    } else if (waitingSecond && !ownerRaw && elapsed(now, releasedAt, DOUBLE_MS)) {
      queueAction(Action::Single);
    } else if (waitingSecond && elapsed(now, releasedAt, DOUBLE_MS + DEBOUNCE_MS)) {
      queueAction(Action::Single);
    }
  }

  while (Serial.available()) {
    char c = Serial.read();
    if (c == 's') {
      if (mode != Mode::Idle) closeSession();
    } else if (c == 'i') {
      Serial.printf("mode=%d chosen=%u active=%u connected=%d subscribed=%d initialized=%d encrypted=%d\n",
                    int(mode), serialTarget + 1, s3xy_identity() + 1, s3xy_connected(), s3xy_ready(),
                    s3xy_initialized(), s3xy_encrypted());
      s3xy_print_identities();
    } else if (c == 'L') {
      flog_dump();
    } else if (c == 'C') {
      flog_clear();
    } else if (c == 'h' || c == '?') {
      printHelp();
    } else if (c >= '1' && c < '1' + NUM_BUTTONS) {
      serialTarget = c - '1';
      Serial.printf("Serial commands now act on button %u\n", serialTarget + 1);
    } else if (mode == Mode::Pair && (c == 'p' || c == 'd' || c == 'l')) {
      // Send on the connection that is already open in the pair window.
      started = millis();
      queueAction(c == 'p' ? Action::Single : c == 'd' ? Action::Double : Action::Long);
    } else if (mode == Mode::Idle) {
      if (c == 'a') {
        if (beginSession(serialTarget, Mode::Pair))
          flog("Pair window open for button %u (%lu s)", serialTarget + 1, PAIR_MS / 1000);
      } else if (c == 'p' || c == 'd' || c == 'l') {
        if (beginSession(serialTarget, Mode::Pending))
          queueAction(c == 'p' ? Action::Single : c == 'd' ? Action::Double : Action::Long);
      } else if (c == 'f') {
        flog("Forget bonds of button %u: %s", serialTarget + 1,
                      s3xy_forget_identity(serialTarget) ? "done" : "failed (busy)");
      }
    }
  }

  now = millis();
  if (mode != Mode::Idle && mode != Mode::Closing && !sawConnect && s3xy_connected()) {
    sawConnect = true;
    flog("Button %u: Commander connected %lu ms after advertising started", owner + 1,
                  now - started);
  }
  if (mode == Mode::Pending) {
    if (elapsed(now, started, TIMEOUT_MS)) {
      flog("Timeout: button %u command dropped (connected=%d subscribed=%d encrypted=%d B6=%d)", owner + 1, s3xy_connected(), s3xy_ready(), s3xy_encrypted(), s3xy_initialized());
      closeSession();
    } else if (sendNow(now)) {
      if (action == Action::Single) s3xy_send_single();
      else if (action == Action::Double) s3xy_send_double();
      else s3xy_send_long();
      flog("Button %u %s submitted after %lu ms (not delivery confirmation)", owner + 1, actionName(action), millis() - started);
      mode = Mode::Flush;
      phaseAt = millis();
    }
  } else if (mode == Mode::Flush && elapsed(now, phaseAt, FLUSH_MS)) {
    closeSession();
  } else if (mode == Mode::Pair && elapsed(now, started, PAIR_MS)) {
    flog("Pair window closed");
    closeSession();
  } else if (mode == Mode::Closing && !s3xy_connected() && elapsed(now, phaseAt, CLOSE_MS)) {
    s3xy_stop_advertising();
    mode = Mode::Idle;
    flog("Idle");
    flog_flush();  // save this press to flash
  }

  // Save other lines (boot, status, pairing) while nothing time-critical runs.
  static uint32_t lastFlush = 0;
  if (mode == Mode::Idle && elapsed(now, lastFlush, 2000)) {
    lastFlush = now;
    flog_flush();
  }
  delay(2);
}
