// Sound.h — звуковые сигналы через PAM8302 без блокировки loop().
#pragma once
#include <Arduino.h>

struct Note {
  uint16_t freq;  // Гц; 0 = пауза
  uint16_t ms;
};

enum Melody : uint8_t {
  SND_OK,       // таблетка выдана
  SND_DENY,     // кнопка нажата, но выдавать нечего
  SND_ERROR,    // таблетка не выпала
  SND_ALARM_A,  // пора принять вид A (один сигнал)
  SND_ALARM_B,  // пора принять вид B (два сигнала)
  SND_ALARM_AB, // оба вида (три сигнала)
  SND_HELLO     // включение / команда BEEP
};

void soundBegin();
void soundPlay(Melody m);
void soundStop();
void soundUpdate();  // вызывать из loop()
