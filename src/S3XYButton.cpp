#include "S3XYButton.h"

#include <Arduino.h>
#include <NimBLEDevice.h>

#include <atomic>
#include <string.h>

// The default NimBLE store (persisted in NVS). We wrap it so every identity
// gets its own bonds: see "Per-identity bond store" below.
extern "C" {
int ble_store_config_read(int obj_type, const union ble_store_key* key, union ble_store_value* value);
int ble_store_config_write(int obj_type, const union ble_store_value* val);
int ble_store_config_delete(int obj_type, const union ble_store_key* key);
}

#define S3XY_LOGF(fmt, ...) Serial.printf("[%lu ms] " fmt "\n", millis(), ##__VA_ARGS__)

// ---- UUIDs ----
static const char* SERVICE_UUID = "00003d46-87d2-479e-7e45-8551415a6de1";
static const char* CHAR_NOTIFY_UUID = "00003d50-87d2-479e-7e45-8551415a6de1";
static const char* CHAR_ID_UUID = "00003d49-87d2-479e-7e45-8551415a6de1";

// ---- State ----
static NimBLEServer* g_server = nullptr;
static NimBLECharacteristic* g_notify = nullptr;
static NimBLECharacteristic* g_id = nullptr;
static SemaphoreHandle_t g_notifyLock = nullptr;

static std::atomic<bool> g_connected{false};
static std::atomic<bool> g_subscribed{false};
static std::atomic<bool> g_initialized{false};
static std::atomic<bool> g_encrypted{false};
static std::atomic<bool> g_advertiseRequested{false};
static std::atomic<uint16_t> g_connHandle{BLE_HS_CONN_HANDLE_NONE};

static uint8_t g_count = 1;
static std::atomic<uint8_t> g_active{0};  // active identity, also read by the store wrapper
static uint8_t g_addr[S3XY_MAX_IDENTITIES][6];
static uint8_t g_buttonId[S3XY_MAX_IDENTITIES][10];

static s3xy_cb_t g_onConnect = nullptr;
static s3xy_cb_t g_onDisconnect = nullptr;

// ---- Per-identity bond store ----
//
// NimBLE keys bonds and CCCDs by the peer (Commander) address only. All our
// identities talk to the same Commander, so without help they would overwrite
// each other's keys. We tag the peer address type with the active identity
// (upper nibble) before handing it to the default store, and strip the tag on
// the way out. Identity 0 uses the untagged form.

static inline bool is_any(const ble_addr_t& a) {
  static const ble_addr_t any = {};
  return ble_addr_cmp(&a, &any) == 0;
}
static inline void tag_addr(ble_addr_t& a, uint8_t ident) {
  a.type = (a.type & 0x0F) | (uint8_t)(ident << 4);
}
static inline uint8_t tag_of(const ble_addr_t& a) {
  return a.type >> 4;
}
static inline void untag_addr(ble_addr_t& a) {
  a.type &= 0x0F;
}
static bool tagged_type(int obj_type) {
  return obj_type == BLE_STORE_OBJ_TYPE_OUR_SEC || obj_type == BLE_STORE_OBJ_TYPE_PEER_SEC ||
         obj_type == BLE_STORE_OBJ_TYPE_CCCD;
}
static ble_addr_t* key_addr(int obj_type, union ble_store_key* k) {
  return obj_type == BLE_STORE_OBJ_TYPE_CCCD ? &k->cccd.peer_addr : &k->sec.peer_addr;
}
static uint8_t* key_idx(int obj_type, union ble_store_key* k) {
  return obj_type == BLE_STORE_OBJ_TYPE_CCCD ? &k->cccd.idx : &k->sec.idx;
}
static ble_addr_t* value_addr(int obj_type, union ble_store_value* v) {
  return obj_type == BLE_STORE_OBJ_TYPE_CCCD ? &v->cccd.peer_addr : &v->sec.peer_addr;
}

// Read with the raw (tagged) view for a given identity.
static int store_read_ident(int obj_type, const union ble_store_key* key, union ble_store_value* value,
                            uint8_t ident) {
  union ble_store_key k = *key;
  ble_addr_t* addr = key_addr(obj_type, &k);
  if (!is_any(*addr)) {
    tag_addr(*addr, ident);
    return ble_store_config_read(obj_type, &k, value);
  }
  // "Any peer": return the idx-th entry that belongs to this identity.
  uint8_t wanted = *key_idx(obj_type, &k);
  uint8_t seen = 0;
  for (uint16_t j = 0; j < 256; ++j) {
    *key_idx(obj_type, &k) = (uint8_t)j;
    int rc = ble_store_config_read(obj_type, &k, value);
    if (rc != 0) return rc;
    if (tag_of(*value_addr(obj_type, value)) != ident) continue;
    if (seen++ == wanted) return 0;
  }
  return BLE_HS_ENOENT;
}

static int store_read(int obj_type, const union ble_store_key* key, union ble_store_value* value) {
  if (!tagged_type(obj_type)) return ble_store_config_read(obj_type, key, value);
  int rc = store_read_ident(obj_type, key, value, g_active.load());
  if (rc == 0) untag_addr(*value_addr(obj_type, value));
  return rc;
}

static int store_write(int obj_type, const union ble_store_value* val) {
  if (!tagged_type(obj_type)) return ble_store_config_write(obj_type, val);
  union ble_store_value v = *val;
  tag_addr(*value_addr(obj_type, &v), g_active.load());
  return ble_store_config_write(obj_type, &v);
}

static int store_delete_ident(int obj_type, const union ble_store_key* key, uint8_t ident) {
  union ble_store_key k = *key;
  ble_addr_t* addr = key_addr(obj_type, &k);
  if (!is_any(*addr)) {
    tag_addr(*addr, ident);
    return ble_store_config_delete(obj_type, &k);
  }
  // "Any peer" (used by ble_store_clear): delete the first entry of this identity.
  union ble_store_value v;
  int rc = store_read_ident(obj_type, key, &v, ident);
  if (rc != 0) return rc;
  union ble_store_key exact;
  memset(&exact, 0, sizeof(exact));
  if (obj_type == BLE_STORE_OBJ_TYPE_CCCD) {
    exact.cccd.peer_addr = v.cccd.peer_addr;
    exact.cccd.chr_val_handle = v.cccd.chr_val_handle;
  } else {
    exact.sec.peer_addr = v.sec.peer_addr;
  }
  return ble_store_config_delete(obj_type, &exact);
}

static int store_delete(int obj_type, const union ble_store_key* key) {
  if (!tagged_type(obj_type)) return ble_store_config_delete(obj_type, key);
  return store_delete_ident(obj_type, key, g_active.load());
}

static int count_bonds(uint8_t ident) {
  union ble_store_key k;
  memset(&k, 0, sizeof(k));
  union ble_store_value v;
  int n = 0;
  while (true) {
    k.sec.idx = (uint8_t)n;
    if (store_read_ident(BLE_STORE_OBJ_TYPE_PEER_SEC, &k, &v, ident) != 0) break;
    ++n;
  }
  return n;
}

// ---- Helpers ----
static void notifyBytes(const uint8_t* data, size_t len) {
  if (!g_subscribed || !g_notify) return;
  uint16_t h = g_connHandle.load();
  if (h == BLE_HS_CONN_HANDLE_NONE) return;
  xSemaphoreTake(g_notifyLock, portMAX_DELAY);
  bool ok = g_notify->notify(data, len, h);
  xSemaphoreGive(g_notifyLock);
  if (!ok) S3XY_LOGF("Notify failed (%u bytes)", (unsigned)len);
}

static void apply_identity(uint8_t index) {
  NimBLEDevice::setOwnAddr(g_addr[index]);
  NimBLEDevice::setOwnAddrType(BLE_OWN_ADDR_RANDOM);
  if (g_id) g_id->setValue(g_buttonId[index], sizeof(g_buttonId[index]));
}

static String addr_str(const uint8_t a[6]) {
  char buf[18];
  snprintf(buf, sizeof(buf), "%02X:%02X:%02X:%02X:%02X:%02X", a[5], a[4], a[3], a[2], a[1], a[0]);
  return String(buf);
}

// ---- Callbacks ----
class ServerCB : public NimBLEServerCallbacks {
  void onConnect(NimBLEServer*, NimBLEConnInfo& info) override {
    g_connHandle = info.getConnHandle();
    g_subscribed = false;
    g_initialized = false;
    g_encrypted = info.isEncrypted();
    g_connected = true;
    S3XY_LOGF("Connected (button %u) from %s", g_active.load() + 1, info.getAddress().toString().c_str());
    // Ask for encryption like the Bluedroid version did (security request).
    NimBLEDevice::startSecurity(info.getConnHandle());
    if (g_onConnect) g_onConnect();
  }
  void onDisconnect(NimBLEServer*, NimBLEConnInfo&, int reason) override {
    g_connected = false;
    g_subscribed = false;
    g_initialized = false;
    g_encrypted = false;
    g_connHandle = BLE_HS_CONN_HANDLE_NONE;
    S3XY_LOGF("Disconnected, reason 0x%02X", reason & 0xFF);
    if (g_onDisconnect) g_onDisconnect();
    if (g_advertiseRequested) NimBLEDevice::startAdvertising();
  }
  void onAuthenticationComplete(NimBLEConnInfo& info) override {
    g_encrypted = info.isEncrypted();
    S3XY_LOGF("Authentication: %s, bonded=%d", info.isEncrypted() ? "OK" : "failed", info.isBonded());
  }
};

class NotifyCB : public NimBLECharacteristicCallbacks {
  void onSubscribe(NimBLECharacteristic*, NimBLEConnInfo&, uint16_t subValue) override {
    g_subscribed = (subValue & 0x01) != 0;
    S3XY_LOGF("Notifications %s", g_subscribed ? "enabled" : "disabled");
  }
};

class IdCB : public NimBLECharacteristicCallbacks {
  void onRead(NimBLECharacteristic*, NimBLEConnInfo&) override {
    S3XY_LOGF("ID read");
  }
  void onWrite(NimBLECharacteristic* c, NimBLEConnInfo& info) override {
    NimBLEAttValue v = c->getValue();
    const uint8_t* data = v.data();
    size_t len = v.size();

    Serial.printf("[%lu ms] ID write (%u):", millis(), (unsigned)len);
    for (size_t i = 0; i < len; ++i) Serial.printf(" %02X", data[i]);
    Serial.println();

    if (len == 1 && data[0] == 0xB6) {
      const uint8_t resp[] = {0xC7, 0x00, 0x01};
      notifyBytes(resp, sizeof(resp));
      g_initialized = true;
      S3XY_LOGF("Commander initialization request (B6)");
    } else if (len == 1 && data[0] == 0xA1) {
      S3XY_LOGF("Unpair request (A1) -> disconnect");
      g_advertiseRequested = false;
      g_server->disconnect(info.getConnHandle());
    } else if (len == 4 && data[0] == 0xA4) {
      const uint8_t resp[] = {0xA4, 0x00, data[1], data[2]};
      notifyBytes(resp, sizeof(resp));
      S3XY_LOGF("Rename handled");
    }
  }
};

// ---- Public API ----
void s3xy_begin(uint8_t count, const char* deviceName) {
  if (count < 1) count = 1;
  if (count > S3XY_MAX_IDENTITIES) count = S3XY_MAX_IDENTITIES;
  g_count = count;
  g_notifyLock = xSemaphoreCreateMutex();

  // Static random address per identity, derived from the chip MAC so it is
  // stable across reboots and unique per board. Byte order: [0] = LSB.
  uint64_t mac = ESP.getEfuseMac();
  for (uint8_t i = 0; i < count; ++i) {
    for (int b = 0; b < 6; ++b) g_addr[i][b] = (uint8_t)(mac >> (8 * b));
    g_addr[i][0] ^= (uint8_t)(0x35 + i);
    g_addr[i][5] |= 0xC0;  // static random address
    const uint8_t base[10] = {'S', 'A', 'B', 'R', 'I', 'N', 'A', 'S', 'N', (uint8_t)('1' + i)};
    memcpy(g_buttonId[i], base, sizeof(base));
  }

  NimBLEDevice::init(deviceName ? deviceName : "ENH_BTN");

  // Route bond storage through the per-identity wrapper.
  ble_hs_cfg.store_read_cb = store_read;
  ble_hs_cfg.store_write_cb = store_write;
  ble_hs_cfg.store_delete_cb = store_delete;

  // Just Works, LE Secure Connections, bonding. Only the encryption key is
  // distributed: an identity key would carry the same identity for every
  // virtual button.
  NimBLEDevice::setSecurityAuth(true, false, true);
  NimBLEDevice::setSecurityIOCap(BLE_HS_IO_NO_INPUT_OUTPUT);
  NimBLEDevice::setSecurityInitKey(BLE_SM_PAIR_KEY_DIST_ENC);
  NimBLEDevice::setSecurityRespKey(BLE_SM_PAIR_KEY_DIST_ENC);

  g_server = NimBLEDevice::createServer();
  g_server->setCallbacks(new ServerCB());
  g_server->advertiseOnDisconnect(false);

  NimBLEService* svc = g_server->createService(SERVICE_UUID);
  g_notify = svc->createCharacteristic(CHAR_NOTIFY_UUID, NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::NOTIFY);
  g_notify->setCallbacks(new NotifyCB());
  const uint8_t zero = 0x00;
  g_notify->setValue(&zero, 1);

  g_id = svc->createCharacteristic(CHAR_ID_UUID, NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::WRITE |
                                                     NIMBLE_PROPERTY::READ_ENC | NIMBLE_PROPERTY::WRITE_ENC);
  g_id->setCallbacks(new IdCB());
  g_server->start();

  NimBLEAdvertising* adv = NimBLEDevice::getAdvertising();
  NimBLEAdvertisementData advData, scanResp;
  advData.setFlags(BLE_HS_ADV_F_DISC_GEN | BLE_HS_ADV_F_BREDR_UNSUP);
  advData.setAppearance(0x0000);
  advData.setName(deviceName ? deviceName : "ENH_BTN");
  scanResp.setCompleteServices(NimBLEUUID(SERVICE_UUID));
  adv->setAdvertisementData(advData);
  adv->setScanResponseData(scanResp);
  adv->enableScanResponse(true);

  g_active = 0;
  apply_identity(0);
  S3XY_LOGF("BLE idle; %u virtual buttons; advertising disabled", count);
}

void s3xy_loop() {}

bool s3xy_select_identity(uint8_t index) {
  if (index >= g_count) return false;
  if (index == g_active.load()) return true;
  if (g_connected || NimBLEDevice::getAdvertising()->isAdvertising()) return false;
  g_active = index;
  apply_identity(index);
  return true;
}

uint8_t s3xy_identity() {
  return g_active.load();
}
uint8_t s3xy_identity_count() {
  return g_count;
}

void s3xy_start_advertising() {
  g_advertiseRequested = true;
  if (!g_connected) {
    apply_identity(g_active.load());  // re-apply in case the host was reset
    if (!NimBLEDevice::startAdvertising()) S3XY_LOGF("Advertising failed to start");
  }
}

void s3xy_stop_advertising() {
  g_advertiseRequested = false;
  NimBLEDevice::stopAdvertising();
}

void s3xy_disconnect() {
  s3xy_stop_advertising();
  uint16_t h = g_connHandle.load();
  if (g_connected && g_server && h != BLE_HS_CONN_HANDLE_NONE) g_server->disconnect(h);
}

bool s3xy_connected() {
  return g_connected;
}
bool s3xy_ready() {
  return g_connected && g_subscribed;
}
bool s3xy_initialized() {
  return g_initialized;
}
bool s3xy_encrypted() {
  return g_encrypted;
}

void s3xy_send_single() {
  if (!s3xy_ready()) return;
  const uint8_t p1[] = {0x01};
  const uint8_t p0[] = {0x00};
  const uint8_t pC1[] = {0xC1, 0x01};
  notifyBytes(p1, sizeof(p1));
  delay(5);
  notifyBytes(p0, sizeof(p0));
  delay(5);
  notifyBytes(pC1, sizeof(pC1));
  delay(5);
  notifyBytes(p0, sizeof(p0));
  delay(5);
}

void s3xy_send_long() {
  if (!s3xy_ready()) return;
  const uint8_t p[] = {0xC3, 0x01};
  notifyBytes(p, sizeof(p));
  delay(5);
}

void s3xy_send_double() {
  if (!s3xy_ready()) return;
  const uint8_t p[] = {0xC1, 0x02};
  notifyBytes(p, sizeof(p));
  delay(5);
}

bool s3xy_forget_identity(uint8_t index) {
  if (index >= g_count) return false;
  if (g_connected || NimBLEDevice::getAdvertising()->isAdvertising()) return false;
  const int types[] = {BLE_STORE_OBJ_TYPE_OUR_SEC, BLE_STORE_OBJ_TYPE_PEER_SEC, BLE_STORE_OBJ_TYPE_CCCD};
  union ble_store_key k;
  memset(&k, 0, sizeof(k));
  for (int t : types) {
    while (store_delete_ident(t, &k, index) == 0) {
    }
  }
  return true;
}

void s3xy_print_identities() {
  for (uint8_t i = 0; i < g_count; ++i) {
    Serial.printf("  button %u: addr %s (random static), id %.10s, bonds %d%s\n", i + 1,
                  addr_str(g_addr[i]).c_str(), (const char*)g_buttonId[i], count_bonds(i),
                  i == g_active.load() ? "  <- active" : "");
  }
}

void s3xy_on_connect(s3xy_cb_t cb) {
  g_onConnect = cb;
}
void s3xy_on_disconnect(s3xy_cb_t cb) {
  g_onDisconnect = cb;
}
