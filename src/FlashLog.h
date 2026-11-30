#pragma once
#include <stdarg.h>

// Log that prints to Serial and also keeps the lines in flash (LittleFS), so a
// test in the car without a laptop can be read out afterwards.
//
// Lines are buffered in RAM and written to flash by flog_flush(), which must be
// called from loop() (never from a BLE callback). The file is rotated at
// FLOG_MAX_BYTES, keeping one previous file, so at most ~2x that is stored.

#ifndef FLOG_MAX_BYTES
#define FLOG_MAX_BYTES 32768
#endif

void flog_begin();                      // mount LittleFS and write a boot marker
void flog(const char* fmt, ...) __attribute__((format(printf, 1, 2)));
void flog_flush();                      // write buffered lines to flash
void flog_dump();                       // print stored log to Serial
void flog_clear();                      // delete stored log
