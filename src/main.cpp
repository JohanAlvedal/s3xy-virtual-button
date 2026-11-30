#include <Arduino.h>
#include "S3XYButton.h"

// GPIO4 -> normally open switch -> GND.
#ifndef S3XY_BUTTON_PIN
#define S3XY_BUTTON_PIN 4
#endif
constexpr uint32_t DEBOUNCE_MS = 30, DOUBLE_MS = 300, LONG_MS = 700;
constexpr uint32_t TIMEOUT_MS = 5000, FLUSH_MS = 250, PAIR_MS = 30000;
enum class Mode { Idle, Pair, Gesture, Pending, Flush, Closing };
enum class Action { Single, Double, Long };
Mode mode = Mode::Idle;
Action action = Action::Single;
uint32_t started, pressedAt, releasedAt, changedAt, phaseAt;
bool raw, stable, armed, held, second, waitingSecond;
bool elapsed(uint32_t now, uint32_t then, uint32_t ms) { return now - then >= ms; }

void closeSession() {
  mode = Mode::Closing;
  phaseAt = millis();
  s3xy_disconnect();
}
void beginSession(Mode next) {
  started = millis();
  mode = next;
  s3xy_start_advertising();
  Serial.printf("[%lu ms] Advertising requested\n", started);
}
void queueAction(Action a) {
  action = a;
  mode = Mode::Pending;
  Serial.printf("[%lu ms] Gesture: %s\n", millis(),
    a == Action::Single ? "single" : a == Action::Double ? "double" : "long");
}
void setup() {
  pinMode(S3XY_BUTTON_PIN, INPUT_PULLUP);
  s3xy_begin("ENH_BTN", false);
  raw = stable = digitalRead(S3XY_BUTTON_PIN) == LOW;
  armed = !stable;
  changedAt = millis();
  Serial.println("Idle. GPIO4 switch or serial: a=pair, p=single, d=double, l=long, s=stop, i=status");
}
void loop() {
  s3xy_loop();
  uint32_t now = millis();
  bool sample = digitalRead(S3XY_BUTTON_PIN) == LOW;
  if (sample != raw) { raw = sample; changedAt = now; }
  if (raw != stable && elapsed(now, changedAt, DEBOUNCE_MS)) {
    stable = raw;
    if (!stable && !armed) armed = true;
    if (stable && armed) {
      if (mode == Mode::Idle) {
        beginSession(Mode::Gesture);
        pressedAt = now;
        held = true; second = false; waitingSecond = false;
      } else if (mode == Mode::Gesture && waitingSecond && !elapsed(now, releasedAt, DOUBLE_MS)) {
        second = true; waitingSecond = false; held = true; pressedAt = now;
      }
    } else if (!stable && mode == Mode::Gesture && held) {
      held = false;
      if (elapsed(now, pressedAt, LONG_MS)) queueAction(Action::Long);
      else if (second) queueAction(Action::Double);
      else { waitingSecond = true; releasedAt = now; }
    }
  }
  if (mode == Mode::Gesture) {
    if (held && elapsed(now, pressedAt, LONG_MS)) { held = false; queueAction(Action::Long); }
    else if (waitingSecond && !raw && elapsed(now, releasedAt, DOUBLE_MS)) queueAction(Action::Single);
    else if (waitingSecond && elapsed(now, releasedAt, DOUBLE_MS + DEBOUNCE_MS)) queueAction(Action::Single);
  }
  while (Serial.available()) {
    char c = Serial.read();
    if (c == 's') closeSession();
    else if (c == 'i') Serial.printf("mode=%d connected=%d subscribed=%d initialized=%d\n",
      int(mode), s3xy_connected(), s3xy_ready(), s3xy_initialized());
    else if (mode == Mode::Idle) {
      if (c == 'a') beginSession(Mode::Pair);
      else if (c == 'p' || c == 'd' || c == 'l') {
        beginSession(Mode::Pending);
        queueAction(c == 'p' ? Action::Single : c == 'd' ? Action::Double : Action::Long);
      }
    }
  }
  now = millis();
  if (mode == Mode::Pending) {
    if (elapsed(now, started, TIMEOUT_MS)) {
      Serial.println("Timeout: command dropped, no retry"); closeSession();
    } else if (s3xy_ready() && s3xy_initialized()) {
      if (action == Action::Single) s3xy_send_single();
      else if (action == Action::Double) s3xy_send_double();
      else s3xy_send_long();
      Serial.printf("Notification submitted after %lu ms (not delivery confirmation)\n", millis() - started);
      mode = Mode::Flush; phaseAt = millis();
    }
  } else if (mode == Mode::Flush && elapsed(now, phaseAt, FLUSH_MS)) closeSession();
  else if (mode == Mode::Pair && elapsed(now, started, PAIR_MS)) closeSession();
  else if (mode == Mode::Closing && !s3xy_connected() && elapsed(now, phaseAt, 500)) {
    s3xy_stop_advertising();
    mode = Mode::Idle;
    Serial.println("Idle");
  }
  delay(2);
}
