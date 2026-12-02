#include "Dispenser.h"
#include "Config.h"
#include "Settings.h"

Dispenser dispenser;

void Dispenser::begin() {
  // Подтяжка: если датчик не подключён, пин стабильно читается как «пусто»
  // (при IR_ACTIVE = LOW), а не ловит наводки. Модулю TCRT5000 она не мешает.
  pinMode(PIN_IR, INPUT_PULLUP);
  // Серво при включении НЕ подключаем: оно не должно дёргаться и ронять таблетку.
  // Считаем, что механизм стоит в покое; при первом движении серво встанет в REST.
  cur_ = target_ = settings.rest;
}

const __FlashStringHelper *Dispenser::stateName() const {
  switch (state_) {
    case IDLE:    return cur_ != target_ ? F("MOVING") : F("IDLE");
    case HOMING:  return F("HOMING");
    case PRELOAD: return F("PRELOAD");
    case TO_DROP: return F("TO_DROP");
    case HOLD:    return F("HOLD");
    case RETURN:  return F("RETURN");
    default:      return F("SETTLE");
  }
}

// ---------- Движение ----------

void Dispenser::moveTo(int target) {
  target_ = constrain(target, 0, 180);
  if (!servo_.attached()) {
    servo_.write(cur_);  // write до attach задаёт стартовый импульс — без рывка в 90°
    servo_.attach(PIN_SERVO);
  }
  lastStep_ = millis();
  arriveAt_ = lastStep_;
}

// Делает очередной шаг к цели. true — серво уже на месте.
bool Dispenser::motionDone() {
  uint32_t now = millis();
  if (cur_ != target_) {
    if (settings.stepMs == 0) {
      // Без плавного хода: командуем сразу конечный угол и ждём расчётное время.
      uint16_t delta = abs(target_ - cur_);
      cur_ = target_;
      servo_.write(cur_);
      arriveAt_ = now + (uint32_t)delta * SERVO_TRAVEL_MS_PER_DEG + 50;
    } else if (now - lastStep_ >= settings.stepMs) {
      cur_ += (target_ > cur_) ? 1 : -1;
      servo_.write(cur_);
      lastStep_ = now;
      if (cur_ == target_) arriveAt_ = now + 50;
    }
    return false;
  }
  return (int32_t)(now - arriveAt_) >= 0;
}

// ---------- Внешние команды ----------

bool Dispenser::request(uint8_t ch, uint8_t n) {
  if (ch > CH_B || n == 0 || queue_[ch] + n > MAX_QUEUE) return false;
  queue_[ch] += n;
  if (state_ == IDLE) startNext();
  return true;
}

bool Dispenser::manualMove(int angle) {
  if (busy()) return false;
  moveTo(angle);
  return true;
}

void Dispenser::stop() {
  queue_[CH_A] = queue_[CH_B] = 0;
  retried_ = false;
  state_ = IDLE;
  moveTo(settings.rest);
}

// ---------- Цикл выдачи ----------

void Dispenser::enter(State s) {
  state_ = s;
  stateStart_ = millis();
}

void Dispenser::startNext() {
  if (queue_[CH_A] > 0) ch_ = CH_A;
  else if (queue_[CH_B] > 0) ch_ = CH_B;
  else {
    state_ = IDLE;
    return;
  }
  retried_ = false;
  beginCycle();
}

void Dispenser::beginCycle() {
  pillSeen_ = false;
  if (cur_ != settings.rest || target_ != settings.rest) {
    // После калибровки (MOVE) серво может стоять где угодно — сначала в покой.
    moveTo(settings.rest);
    enter(HOMING);
  } else {
    moveTo(settings.drop[ch_]);
    enter(TO_DROP);
  }
}

void Dispenser::finishCycle() {
  if (settings.verify && !pillSeen_) {
    if (!retried_) {
      retried_ = true;  // одна повторная попытка
      beginCycle();
      return;
    }
    uint8_t failed = ch_;
    queue_[CH_A] = queue_[CH_B] = 0;  // при заклинивании остальное не выдаём
    state_ = IDLE;
    onDispenseFailed(failed);
    return;
  }
  queue_[ch_]--;
  onDispensed(ch_);
  startNext();
}

void Dispenser::update() {
  uint32_t now = millis();

  // Датчик опрашиваем всё время, пока таблетка может падать.
  if (state_ >= TO_DROP && digitalRead(PIN_IR) == IR_ACTIVE) pillSeen_ = true;

  switch (state_) {
    case IDLE:
      // Здесь же отрабатывается ручной MOVE и возврат после STOP.
      if (servo_.attached() && motionDone() && now - arriveAt_ >= SERVO_DETACH_MS) {
        servo_.detach();
      }
      break;

    case HOMING:
      if (motionDone()) enter(PRELOAD);
      break;

    case PRELOAD:
      if (now - stateStart_ >= settings.pauseMs) {
        moveTo(settings.drop[ch_]);
        enter(TO_DROP);
      }
      break;

    case TO_DROP:
      if (motionDone()) enter(HOLD);
      break;

    case HOLD:
      if (now - stateStart_ >= settings.holdMs) {
        moveTo(settings.rest);
        enter(RETURN);
      }
      break;

    case RETURN:
      if (motionDone()) enter(SETTLE);
      break;

    case SETTLE:
      if (now - stateStart_ >= settings.pauseMs) finishCycle();
      break;
  }
}
