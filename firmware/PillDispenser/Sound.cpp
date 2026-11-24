#include "Sound.h"
#include "Config.h"

static const Note M_OK[] PROGMEM = {{1047, 90}, {1568, 140}};
static const Note M_DENY[] PROGMEM = {{220, 200}};
static const Note M_ERROR[] PROGMEM = {{330, 250}, {0, 80}, {220, 250}, {0, 80}, {165, 400}};
static const Note M_ALARM_A[] PROGMEM = {{1760, 300}};
static const Note M_ALARM_B[] PROGMEM = {{1760, 180}, {0, 120}, {1760, 180}};
static const Note M_ALARM_AB[] PROGMEM = {{1760, 150}, {0, 100}, {1760, 150}, {0, 100}, {1760, 150}};
static const Note M_HELLO[] PROGMEM = {{880, 100}, {1175, 100}, {1568, 150}};

#define MELODY(m) m, (uint8_t)(sizeof(m) / sizeof(Note))

static const Note *cur = nullptr;
static uint8_t curLen = 0;
static uint8_t curIdx = 0;
static uint32_t noteStart = 0;
static uint16_t noteMs = 0;

static void startNote() {
  Note n;
  memcpy_P(&n, &cur[curIdx], sizeof(Note));
  if (n.freq) tone(PIN_SPEAKER, n.freq);
  else noTone(PIN_SPEAKER);
  noteMs = n.ms;
  noteStart = millis();
}

static void start(const Note *melody, uint8_t len) {
  cur = melody;
  curLen = len;
  curIdx = 0;
  digitalWrite(PIN_AMP_SD, HIGH);  // разбудить усилитель
  startNote();
}

void soundBegin() {
  pinMode(PIN_SPEAKER, OUTPUT);
  pinMode(PIN_AMP_SD, OUTPUT);
  digitalWrite(PIN_AMP_SD, LOW);  // усилитель спит, пока молчим
}

void soundPlay(Melody m) {
  switch (m) {
    case SND_OK:       start(MELODY(M_OK)); break;
    case SND_DENY:     start(MELODY(M_DENY)); break;
    case SND_ERROR:    start(MELODY(M_ERROR)); break;
    case SND_ALARM_A:  start(MELODY(M_ALARM_A)); break;
    case SND_ALARM_B:  start(MELODY(M_ALARM_B)); break;
    case SND_ALARM_AB: start(MELODY(M_ALARM_AB)); break;
    case SND_HELLO:    start(MELODY(M_HELLO)); break;
  }
}

void soundStop() {
  cur = nullptr;
  noTone(PIN_SPEAKER);
  digitalWrite(PIN_AMP_SD, LOW);
}

void soundUpdate() {
  if (!cur || millis() - noteStart < noteMs) return;
  if (++curIdx >= curLen) soundStop();
  else startNote();
}
