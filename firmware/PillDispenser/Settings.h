// Settings.h — калибровка и параметры, которые переживают выключение питания.
#pragma once
#include <Arduino.h>

struct Settings {
  uint8_t rest;             // угол покоя
  uint8_t drop[2];          // углы выдачи: [0] = A, [1] = B
  uint16_t holdMs;          // удержание в угле выдачи
  uint8_t stepMs;           // мс на градус, 0 = без плавного хода
  uint16_t pauseMs;         // пауза в покое между циклами
  uint8_t verify;           // проверка датчиком TCRT5000
  uint8_t buttonMode;       // 0 = кнопка только по напоминанию, 1 = ещё и ручная выдача
  uint16_t remindTimeoutS;  // через сколько секунд напоминание считается пропущенным
};

extern Settings settings;

void settingsDefaults();  // заводские значения в ОЗУ
bool settingsLoad();      // из EEPROM; false, если там пусто или мусор (тогда остаются заводские)
void settingsSave();      // в EEPROM
