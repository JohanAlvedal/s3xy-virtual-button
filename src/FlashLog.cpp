#include "FlashLog.h"

#include <Arduino.h>
#include <FS.h>
#include <LittleFS.h>
#include <Preferences.h>

static const char* LOG_FILE = "/log.txt";
static const char* OLD_FILE = "/log.old";

static bool g_mounted = false;
static SemaphoreHandle_t g_lock = nullptr;
static char g_buf[4096];
static size_t g_len = 0;
static bool g_dropped = false;

void flog(const char* fmt, ...) {
  char line[256];
  int n = snprintf(line, sizeof(line), "[%lu ms] ", (unsigned long)millis());
  va_list ap;
  va_start(ap, fmt);
  vsnprintf(line + n, sizeof(line) - n, fmt, ap);
  va_end(ap);
  size_t len = strnlen(line, sizeof(line) - 2);
  if (len == 0 || line[len - 1] != '\n') line[len++] = '\n';
  line[len] = 0;

  Serial.print(line);

  if (!g_lock) return;
  xSemaphoreTake(g_lock, portMAX_DELAY);
  if (g_len + len <= sizeof(g_buf)) {
    memcpy(g_buf + g_len, line, len);
    g_len += len;
  } else {
    g_dropped = true;
  }
  xSemaphoreGive(g_lock);
}

void flog_flush() {
  if (!g_mounted || !g_lock) return;
  static char chunk[sizeof(g_buf)];
  size_t n;
  bool dropped;
  xSemaphoreTake(g_lock, portMAX_DELAY);
  n = g_len;
  memcpy(chunk, g_buf, n);
  g_len = 0;
  dropped = g_dropped;
  g_dropped = false;
  xSemaphoreGive(g_lock);
  if (n == 0 && !dropped) return;

  if (LittleFS.exists(LOG_FILE)) {
    File cur = LittleFS.open(LOG_FILE, "r");
    size_t size = cur ? cur.size() : 0;
    if (cur) cur.close();
    if (size + n > FLOG_MAX_BYTES) {
      LittleFS.remove(OLD_FILE);
      LittleFS.rename(LOG_FILE, OLD_FILE);
    }
  }
  File f = LittleFS.open(LOG_FILE, "a");
  if (!f) return;
  f.write((const uint8_t*)chunk, n);
  if (dropped) f.print("[log] some lines were dropped (buffer full)\n");
  f.close();
}

void flog_begin() {
  g_lock = xSemaphoreCreateMutex();
  g_mounted = LittleFS.begin(true);  // formats the partition on first use
  if (!g_mounted) {
    Serial.println("[log] LittleFS mount failed; log is not saved");
    return;
  }
  Preferences p;
  uint32_t boot = 0;
  if (p.begin("s3xylog", false)) {
    boot = p.getUInt("boot", 0) + 1;
    p.putUInt("boot", boot);
    p.end();
  }
  flog("===== boot %lu =====", (unsigned long)boot);
  flog_flush();
}

static void dump_file(const char* path) {
  File f = LittleFS.open(path, "r");
  if (!f) return;
  uint8_t buf[256];
  while (f.available()) {
    size_t n = f.read(buf, sizeof(buf));
    Serial.write(buf, n);
    delay(2);  // let USB CDC keep up
  }
  f.close();
}

void flog_dump() {
  flog_flush();
  if (!g_mounted) {
    Serial.println("[log] no flash log (mount failed)");
    return;
  }
  Serial.println("----- stored log begin -----");
  dump_file(OLD_FILE);
  dump_file(LOG_FILE);
  Serial.println("----- stored log end -----");
}

void flog_clear() {
  if (g_lock) {
    xSemaphoreTake(g_lock, portMAX_DELAY);
    g_len = 0;
    xSemaphoreGive(g_lock);
  }
  if (g_mounted) {
    LittleFS.remove(OLD_FILE);
    LittleFS.remove(LOG_FILE);
  }
  Serial.println("[log] stored log cleared");
}
