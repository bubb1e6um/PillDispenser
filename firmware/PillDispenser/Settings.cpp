#include "Settings.h"
#include "Config.h"
#include <EEPROM.h>

Settings settings;

// Формат в EEPROM: [магия 2 байта][версия 1 байт][Settings][контрольная сумма 1 байт].
// При изменении структуры Settings увеличьте SETTINGS_VERSION — старые данные будут отброшены.
static const uint16_t SETTINGS_MAGIC = 0x5044;  // "PD"
static const uint8_t SETTINGS_VERSION = 1;
static const int ADDR_MAGIC = 0;
static const int ADDR_VERSION = 2;
static const int ADDR_DATA = 3;
static const int ADDR_SUM = ADDR_DATA + sizeof(Settings);

static uint8_t checksum(const Settings &s) {
  const uint8_t *p = (const uint8_t *)&s;
  uint8_t sum = 0xA5;
  for (uint8_t i = 0; i < sizeof(Settings); i++) sum ^= p[i];
  return sum;
}

void settingsDefaults() {
  settings.rest = DEF_REST;
  settings.drop[CH_A] = DEF_DROP_A;
  settings.drop[CH_B] = DEF_DROP_B;
  settings.holdMs = DEF_HOLD_MS;
  settings.stepMs = DEF_STEP_MS;
  settings.pauseMs = DEF_PAUSE_MS;
  settings.verify = DEF_VERIFY;
  settings.buttonMode = DEF_BUTTON_MODE;
  settings.remindTimeoutS = DEF_REMIND_TIMEOUT_S;
}

bool settingsLoad() {
  uint16_t magic;
  EEPROM.get(ADDR_MAGIC, magic);
  if (magic != SETTINGS_MAGIC || EEPROM.read(ADDR_VERSION) != SETTINGS_VERSION) return false;

  Settings s;
  EEPROM.get(ADDR_DATA, s);
  if (EEPROM.read(ADDR_SUM) != checksum(s)) return false;
  if (s.rest > 180 || s.drop[CH_A] > 180 || s.drop[CH_B] > 180) return false;

  settings = s;
  return true;
}

void settingsSave() {
  // put/update пишут только изменившиеся байты — ресурс EEPROM не тратится зря.
  EEPROM.put(ADDR_MAGIC, SETTINGS_MAGIC);
  EEPROM.update(ADDR_VERSION, SETTINGS_VERSION);
  EEPROM.put(ADDR_DATA, settings);
  EEPROM.update(ADDR_SUM, checksum(settings));
}
