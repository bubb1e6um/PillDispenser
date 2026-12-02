// PillDispenser — прошивка автоматического диспенсера таблеток.
// Плата: Arduino Pro Mini (ATmega328P, 5 В, 16 МГц).
//
// Что умеет эта версия:
//   * выдаёт таблетки двух видов (A и B) по текстовой команде или по кнопке;
//   * углы и тайминги серво настраиваются командами и хранятся в EEPROM;
//   * напоминание звуком, подтверждение кнопкой, событие «пропущено» по таймауту;
//   * команды принимаются по USB (FTDI) и по Bluetooth — одинаковые.
//
// Описание команд — в README.md в корне репозитория.

#include "Config.h"
#include "Settings.h"
#include "Dispenser.h"
#include "Sound.h"

#if USE_BLUETOOTH
#include <SoftwareSerial.h>
SoftwareSerial bt(PIN_BT_RX, PIN_BT_TX);
#endif

// ---------- Вывод ----------

// Пишет сразу в USB и Bluetooth — для событий EVT, которые никто не запрашивал.
class BothPrint : public Print {
 public:
  size_t write(uint8_t c) override {
    Serial.write(c);
#if USE_BLUETOOTH
    bt.write(c);
#endif
    return 1;
  }
};
BothPrint both;
Print *out = &Serial;  // куда отвечать на текущую команду (тот порт, откуда она пришла)

// ---------- Состояние ----------

uint8_t remind[2] = {0, 0};  // сколько таблеток ждут подтверждения кнопкой
uint32_t remindStart = 0;
uint32_t lastAlarm = 0;
bool unsaved = false;        // есть настройки, не записанные в EEPROM

bool remindActive() { return remind[CH_A] || remind[CH_B]; }

void playAlarm() {
  if (remind[CH_A] && remind[CH_B]) soundPlay(SND_ALARM_AB);
  else if (remind[CH_B]) soundPlay(SND_ALARM_B);
  else soundPlay(SND_ALARM_A);
  lastAlarm = millis();
}

void clearReminders() {
  remind[CH_A] = remind[CH_B] = 0;
  soundStop();
}

// ---------- События от диспенсера ----------

void onDispensed(uint8_t ch) {
  both.print(F("EVT DISPENSED "));
  both.println(chName(ch));
  soundPlay(SND_OK);
}

void onDispenseFailed(uint8_t ch) {
  both.print(F("EVT ERROR NOPILL "));
  both.println(chName(ch));
  soundPlay(SND_ERROR);
}

// ---------- Напоминания ----------

void updateReminders() {
  if (!remindActive()) return;
  uint32_t now = millis();
  if (now - remindStart >= (uint32_t)settings.remindTimeoutS * 1000UL) {
    // Пропущенная доза не выдаётся позже сама — только сообщаем.
    for (uint8_t ch = CH_A; ch <= CH_B; ch++) {
      if (remind[ch]) {
        both.print(F("EVT MISSED "));
        both.println(chName(ch));
      }
    }
    clearReminders();
  } else if (now - lastAlarm >= ALARM_PERIOD_MS) {
    playAlarm();
  }
}

// ---------- Кнопка ----------

void onButton(bool longPress) {
  both.println(longPress ? F("EVT BUTTON LONG") : F("EVT BUTTON SHORT"));

  if (remindActive()) {
    // Подтверждение напоминания: выдаём всё, что ждало. Если очередь занята
    // и доза не поместилась, напоминание по ней остаётся — доза не теряется.
    for (uint8_t ch = CH_A; ch <= CH_B; ch++) {
      if (remind[ch] && dispenser.request(ch, remind[ch])) remind[ch] = 0;
    }
    if (remindActive()) soundPlay(SND_DENY);
    else soundStop();
    return;
  }
  if (settings.buttonMode == 1) {
    // Ручной режим: короткое нажатие — вид A, длинное — вид B.
    if (!dispenser.request(longPress ? CH_B : CH_A, 1)) soundPlay(SND_DENY);
    return;
  }
  soundPlay(SND_DENY);  // выдавать нечего
}

bool buttonDown = false;  // кнопка сейчас нажата (после антидребезга)

// Светодиод: горит, пока кнопка нажата; мигает, пока активно напоминание.
void updateLed() {
  bool on = buttonDown || (remindActive() && (millis() / 250) % 2);
  digitalWrite(PIN_LED, on ? HIGH : LOW);
}

void updateButton() {
  static bool raw = false, longFired = false;
  bool &down = buttonDown;
  static uint32_t changedAt = 0, downAt = 0;

  uint32_t now = millis();
  bool r = digitalRead(PIN_BUTTON) == LOW;
  if (r != raw) {
    raw = r;
    changedAt = now;
  }
  if (now - changedAt < BUTTON_DEBOUNCE_MS) return;

  if (raw && !down) {
    down = true;
    downAt = now;
    longFired = false;
  } else if (!raw && down) {
    down = false;
    if (!longFired) onButton(false);
  }
  if (down && !longFired && now - downAt >= BUTTON_LONG_MS) {
    longFired = true;
    onButton(true);
  }
}

// ---------- Разбор команд ----------

int parseChannel(const char *tok) {
  if (!tok || tok[1] != '\0') return -1;
  if (tok[0] == 'A' || tok[0] == '1') return CH_A;
  if (tok[0] == 'B' || tok[0] == '2') return CH_B;
  return -1;
}

// Целое число из строки. false — если там не число.
bool parseNumber(const char *tok, long &value) {
  if (!tok || !*tok) return false;
  char *end;
  value = strtol(tok, &end, 10);
  return *end == '\0';
}

void replyOk() { out->println(F("OK")); }

void replyErr(const __FlashStringHelper *msg) {
  out->print(F("ERR "));
  out->println(msg);
}

long batteryMv() {
  // Делитель 1:2, опорное напряжение = питание 5 В.
  return analogRead(PIN_BATTERY) * 5000L / 1023 * 2;
}

void printSettings() {
  out->print(F("REST "));     out->print(settings.rest);
  out->print(F("  A "));      out->print(settings.drop[CH_A]);
  out->print(F("  B "));      out->println(settings.drop[CH_B]);
  out->print(F("HOLD "));     out->print(settings.holdMs);
  out->print(F("  SPEED "));  out->print(settings.stepMs);
  out->print(F("  PAUSE "));  out->println(settings.pauseMs);
  out->print(F("VERIFY "));   out->print(settings.verify);
  out->print(F("  BUTTON ")); out->print(settings.buttonMode);
  out->print(F("  TIMEOUT "));out->println(settings.remindTimeoutS);
}

void cmdStatus() {
  out->println(F("OK STATUS"));
  out->print(F("FW "));       out->println(F(FW_VERSION));
  out->print(F("STATE "));    out->print(dispenser.stateName());
  out->print(F("  ANGLE "));  out->println(dispenser.angle());
  printSettings();
  out->print(F("QUEUE A "));  out->print(dispenser.queued(CH_A));
  out->print(F(" B "));       out->println(dispenser.queued(CH_B));
  out->print(F("REMIND A ")); out->print(remind[CH_A]);
  out->print(F(" B "));       out->println(remind[CH_B]);
  out->print(F("SENSOR "));   out->println(digitalRead(PIN_IR) == IR_ACTIVE ? F("PILL") : F("EMPTY"));
  out->print(F("BATTERY "));  out->print(batteryMv()); out->println(F(" mV"));
  out->println(unsaved ? F("SETTINGS UNSAVED") : F("SETTINGS SAVED"));
}

void cmdHelp() {
  out->println(F("OK HELP"));
  out->println(F("DISPENSE A|B [n]   выдать n таблеток сейчас"));
  out->println(F("REMIND A|B [n]     напомнить, выдать по кнопке"));
  out->println(F("CANCEL             снять напоминание"));
  out->println(F("STOP               остановить всё, серво в покой"));
  out->println(F("MOVE <угол|+n|-n>  повернуть серво (калибровка)"));
  out->println(F("REST               серво в положение покоя"));
  out->println(F("SET REST|A|B [угол]   без угла - взять текущий"));
  out->println(F("SET HOLD|PAUSE <мс>   SET SPEED <мс/град>"));
  out->println(F("SET VERIFY|BUTTON 0|1   SET TIMEOUT <сек>"));
  out->println(F("SAVE  LOAD  RESET  настройки в EEPROM"));
  out->println(F("STATUS  SENSOR  BEEP  HELP"));
}

// DISPENSE / REMIND: общий разбор «<канал> [кол-во]».
bool parseChannelCount(int &ch, long &n) {
  ch = parseChannel(strtok(nullptr, " "));
  if (ch < 0) {
    replyErr(F("BAD_ARG channel A|B"));
    return false;
  }
  n = 1;
  const char *tok = strtok(nullptr, " ");
  if (tok && (!parseNumber(tok, n) || n < 1 || n > MAX_QUEUE)) {
    replyErr(F("BAD_ARG count 1..5"));
    return false;
  }
  return true;
}

void cmdMove() {
  const char *tok = strtok(nullptr, " ");
  long v;
  if (!parseNumber(tok, v)) return replyErr(F("BAD_ARG angle 0..180 or +n/-n"));
  // Знак в начале означает сдвиг относительно текущего угла.
  // Считаем от цели, а не от текущего шага: несколько MOVE подряд складываются точно.
  if (tok[0] == '+' || tok[0] == '-') v += dispenser.aim();
  if (v < 0 || v > 180) return replyErr(F("BAD_ARG angle 0..180"));
  if (!dispenser.manualMove((int)v)) return replyErr(F("BUSY"));
  out->print(F("OK ANGLE "));
  out->println(v);
}

void cmdSet() {
  const char *name = strtok(nullptr, " ");
  const char *valTok = strtok(nullptr, " ");
  if (!name) return replyErr(F("BAD_ARG parameter"));

  long v = 0;
  bool hasValue = valTok != nullptr;
  if (hasValue && !parseNumber(valTok, v)) return replyErr(F("BAD_ARG number"));

  bool isRest = !strcmp(name, "REST");
  int ch = parseChannel(name);
  if (isRest || ch >= 0) {
    if (!hasValue) v = dispenser.aim();  // «запомнить, где серво стоит сейчас»
    if (v < 0 || v > 180) return replyErr(F("BAD_ARG angle 0..180"));
    if (isRest) settings.rest = v;
    else settings.drop[ch] = v;
  } else {
    if (!hasValue) return replyErr(F("BAD_ARG value"));
    if (!strcmp(name, "HOLD")) {
      if (v < 0 || v > 5000) return replyErr(F("BAD_ARG 0..5000 ms"));
      settings.holdMs = v;
    } else if (!strcmp(name, "PAUSE")) {
      if (v < 0 || v > 5000) return replyErr(F("BAD_ARG 0..5000 ms"));
      settings.pauseMs = v;
    } else if (!strcmp(name, "SPEED")) {
      if (v < 0 || v > 50) return replyErr(F("BAD_ARG 0..50 ms/deg"));
      settings.stepMs = v;
    } else if (!strcmp(name, "VERIFY")) {
      if (v < 0 || v > 1) return replyErr(F("BAD_ARG 0|1"));
      settings.verify = v;
    } else if (!strcmp(name, "BUTTON")) {
      if (v < 0 || v > 1) return replyErr(F("BAD_ARG 0|1"));
      settings.buttonMode = v;
    } else if (!strcmp(name, "TIMEOUT")) {
      if (v < 5 || v > 3600) return replyErr(F("BAD_ARG 5..3600 s"));
      settings.remindTimeoutS = v;
    } else {
      return replyErr(F("BAD_ARG parameter"));
    }
  }
  unsaved = true;
  out->print(F("OK "));
  out->print(name);
  out->print(' ');
  out->println(v);
}

void handleLine(char *line) {
  strupr(line);
  const char *cmd = strtok(line, " ");
  if (!cmd) return;  // пустая строка

  if (!strcmp(cmd, "DISPENSE")) {
    int ch;
    long n;
    if (!parseChannelCount(ch, n)) return;
    if (!dispenser.request(ch, n)) return replyErr(F("QUEUE_FULL"));
    replyOk();
  } else if (!strcmp(cmd, "REMIND")) {
    int ch;
    long n;
    if (!parseChannelCount(ch, n)) return;
    remind[ch] = n;
    remindStart = millis();
    both.print(F("EVT REMIND "));
    both.print(chName(ch));
    both.print(' ');
    both.println(n);
    playAlarm();
    replyOk();
  } else if (!strcmp(cmd, "CANCEL")) {
    clearReminders();
    replyOk();
  } else if (!strcmp(cmd, "STOP")) {
    clearReminders();
    dispenser.stop();
    replyOk();
  } else if (!strcmp(cmd, "MOVE")) {
    cmdMove();
  } else if (!strcmp(cmd, "REST")) {
    if (!dispenser.manualMove(settings.rest)) return replyErr(F("BUSY"));
    replyOk();
  } else if (!strcmp(cmd, "SET")) {
    cmdSet();
  } else if (!strcmp(cmd, "SAVE")) {
    settingsSave();
    unsaved = false;
    replyOk();
  } else if (!strcmp(cmd, "LOAD")) {
    if (!settingsLoad()) return replyErr(F("EEPROM_EMPTY"));
    unsaved = false;
    out->println(F("OK LOADED"));
    printSettings();
  } else if (!strcmp(cmd, "RESET")) {
    settingsDefaults();
    unsaved = true;
    out->println(F("OK DEFAULTS (SAVE to keep)"));
    printSettings();
  } else if (!strcmp(cmd, "STATUS")) {
    cmdStatus();
  } else if (!strcmp(cmd, "SENSOR")) {
    out->print(F("OK SENSOR "));
    out->println(digitalRead(PIN_IR) == IR_ACTIVE ? F("PILL") : F("EMPTY"));
  } else if (!strcmp(cmd, "BEEP")) {
    soundPlay(SND_HELLO);
    replyOk();
  } else if (!strcmp(cmd, "HELP") || !strcmp(cmd, "?")) {
    cmdHelp();
  } else {
    replyErr(F("UNKNOWN_CMD (HELP)"));
  }
}

// Собирает строку из порта посимвольно; по концу строки выполняет команду.
struct LineReader {
  char buf[40];
  uint8_t len = 0;
  bool overflow = false;

  void feed(Stream &port, Print &reply) {
    while (port.available()) {
      char c = port.read();
      if (c == '\r') continue;
      if (c == '\n') {
        buf[len] = '\0';
        out = &reply;
        if (overflow) replyErr(F("LINE_TOO_LONG"));
        else handleLine(buf);
        len = 0;
        overflow = false;
      } else if (len < sizeof(buf) - 1) {
        buf[len++] = c;
      } else {
        overflow = true;
      }
    }
  }
};

LineReader usbReader;
#if USE_BLUETOOTH
LineReader btReader;
#endif

// ---------- setup / loop ----------

void setup() {
  pinMode(PIN_BUTTON, INPUT_PULLUP);
  pinMode(PIN_LED, OUTPUT);
  // Подтяжка на RX: без USB-адаптера вход не висит в воздухе и не ловит мусор.
  pinMode(PIN_USB_RX, INPUT_PULLUP);
  Serial.begin(USB_BAUD);
#if USE_BLUETOOTH
  bt.begin(BT_BAUD);
#endif

  settingsDefaults();
  bool loaded = settingsLoad();
  dispenser.begin();
  soundBegin();

  both.print(F("EVT READY "));
  both.print(F(FW_VERSION));
  both.println(loaded ? F(" SETTINGS_LOADED") : F(" SETTINGS_DEFAULT"));
  soundPlay(SND_HELLO);
}

void loop() {
  usbReader.feed(Serial, Serial);
#if USE_BLUETOOTH
  btReader.feed(bt, bt);
#endif
  updateButton();
  updateLed();
  dispenser.update();
  updateReminders();
  soundUpdate();
}
