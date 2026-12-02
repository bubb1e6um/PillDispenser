// Config.h — пины, константы и значения по умолчанию.
// Распиновка соответствует документу PillDispenser_Pitch (Arduino Pro Mini 5 В / 16 МГц).
#pragma once
#include <Arduino.h>

#define FW_VERSION "0.1.0"

// ---------- Пины ----------
const uint8_t PIN_USB_RX = 0;   // аппаратный UART (FTDI / USB)
const uint8_t PIN_BUTTON = 2;  // кнопка на GND, внутренняя подтяжка
const uint8_t PIN_LED    = 3;   // светодиод-индикатор: анод на пин, катод через резистор на GND
const uint8_t PIN_IR     = 4;  // TCRT5000, выход DO
const uint8_t PIN_SPEAKER = 5;  // вход усилителя PAM8302 (через 1 мкФ + 4.7 кОм)
const uint8_t PIN_AMP_SD = 7;   // PAM8302 SD: HIGH = усилитель включён
const uint8_t PIN_SERVO  = 9;   // сигнал SG90 (с подтяжкой 10 кОм к GND)
const uint8_t PIN_BT_RX  = 10;  // сюда приходит TXD Bluetooth-модуля
const uint8_t PIN_BT_TX  = 11;  // отсюда уходит на RXD модуля (через делитель 1к + 2.2к)
const uint8_t PIN_BATTERY = A0; // середина делителя 470к + 470к

// ---------- Связь ----------
const unsigned long USB_BAUD = 9600;  // FTDI / Serial Monitor
const unsigned long BT_BAUD  = 9600;  // заводская скорость HC-05/HC-06
// 1 — принимать те же команды ещё и по Bluetooth (D10/D11). 0 — только USB.
#define USE_BLUETOOTH 1

// ---------- Датчик таблетки ----------
// Уровень на DO, когда датчик видит таблетку. У большинства модулей TCRT5000 это LOW.
const uint8_t IR_ACTIVE = LOW;

// ---------- Серво ----------
// Оценка скорости SG90 для режима SPEED 0 (прыжок без плавного хода), мс на градус.
const uint8_t SERVO_TRAVEL_MS_PER_DEG = 3;
// Через сколько мс простоя отключать серво (чтобы не гудело и не тратило батарею).
const uint16_t SERVO_DETACH_MS = 1000;

// ---------- Кнопка ----------
const uint16_t BUTTON_DEBOUNCE_MS = 30;
const uint16_t BUTTON_LONG_MS = 800;  // удержание дольше — «длинное» нажатие

// ---------- Напоминание ----------
const uint16_t ALARM_PERIOD_MS = 3000;  // как часто повторять сигнал
const uint8_t MAX_QUEUE = 5;            // максимум таблеток одного вида в очереди

// ---------- Заводские настройки (меняются командами SET, хранятся в EEPROM) ----------
const uint8_t DEF_REST = 90;      // положение покоя (центр)
const uint8_t DEF_DROP_A = 45;    // угол выдачи вида A
const uint8_t DEF_DROP_B = 135;   // угол выдачи вида B
const uint16_t DEF_HOLD_MS = 400; // стоять в угле выдачи
const uint8_t DEF_STEP_MS = 4;    // мс на градус; 0 = максимально быстро
const uint16_t DEF_PAUSE_MS = 500;// пауза в покое, пока следующая таблетка ляжет в гнездо
const uint8_t DEF_VERIFY = 0;     // 1 = проверять выпадение датчиком
const uint8_t DEF_BUTTON_MODE = 1;// 1 = кнопка выдаёт и без напоминания (коротко A, долго B)
const uint16_t DEF_REMIND_TIMEOUT_S = 120;

const uint8_t CH_A = 0;
const uint8_t CH_B = 1;
inline char chName(uint8_t ch) { return ch == CH_A ? 'A' : 'B'; }
