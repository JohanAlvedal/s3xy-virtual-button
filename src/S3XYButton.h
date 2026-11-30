#pragma once
#include <stdint.h>

// Experimental multi-identity S3XY Button emulation (NimBLE).
//
// Each identity is a separate virtual button with its own static random BLE
// address, its own 10-byte ID and its own bond. Only one identity is active at
// a time: select it while idle, advertise, let the Commander connect, send, and
// disconnect.

#ifndef S3XY_MAX_IDENTITIES
#define S3XY_MAX_IDENTITIES 4
#endif

// Init BLE with `count` identities (1..S3XY_MAX_IDENTITIES). Nothing is advertised.
void s3xy_begin(uint8_t count, const char* deviceName = "ENH_BTN");

// Call from loop(). Currently no periodic work.
void s3xy_loop();

// Switch active identity. Only allowed while idle (not connected, not advertising).
bool s3xy_select_identity(uint8_t index);
uint8_t s3xy_identity();
uint8_t s3xy_identity_count();

// Connection control for the active identity.
void s3xy_start_advertising();
void s3xy_stop_advertising();
void s3xy_disconnect();

// State of the active connection.
bool s3xy_connected();
bool s3xy_ready();        // connected + notifications enabled
bool s3xy_initialized();  // Commander sent B6 on this connection
bool s3xy_encrypted();

// Actions (sent to the active connection).
void s3xy_send_single();
void s3xy_send_long();
void s3xy_send_double();

// Delete the bonds stored for one identity (must be idle).
bool s3xy_forget_identity(uint8_t index);

// Print identities, addresses and bond counts to Serial.
void s3xy_print_identities();

typedef void (*s3xy_cb_t)();
void s3xy_on_connect(s3xy_cb_t cb);
void s3xy_on_disconnect(s3xy_cb_t cb);
