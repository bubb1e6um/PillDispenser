// Dispenser.h — управление серво и цикл выдачи одной таблетки.
//
// Механика: одно серво. В покое стоит в углу REST. Чтобы выдать таблетку вида A,
// идёт в угол A и возвращается; для вида B — в угол B и обратно.
// Один цикл «покой → угол выдачи → покой» = одна таблетка.
#pragma once
#include <Arduino.h>
#include <Servo.h>

class Dispenser {
 public:
  void begin();
  void update();  // вызывать из loop() как можно чаще

  // Поставить в очередь n таблеток вида ch. false — очередь переполнена.
  bool request(uint8_t ch, uint8_t n);
  // Ручной поворот для калибровки. false — идёт выдача.
  bool manualMove(int angle);
  // Очистить очередь и вернуться в покой.
  void stop();

  bool busy() const { return state_ != IDLE; }
  int angle() const { return cur_; }
  // Угол, в который серво придёт после ручного MOVE (вне выдачи — цель, а не текущий шаг).
  int aim() const { return state_ == IDLE ? target_ : cur_; }
  uint8_t queued(uint8_t ch) const { return queue_[ch]; }
  const __FlashStringHelper *stateName() const;

 private:
  enum State : uint8_t { IDLE, HOMING, PRELOAD, TO_DROP, HOLD, RETURN, SETTLE };

  void moveTo(int target);
  bool motionDone();
  void startNext();
  void beginCycle();
  void finishCycle();
  void enter(State s);

  Servo servo_;
  State state_ = IDLE;
  int cur_ = 90;     // последний угол, отправленный на серво
  int target_ = 90;
  uint32_t lastStep_ = 0;
  uint32_t arriveAt_ = 0;    // момент, когда серво физически доедет
  uint32_t stateStart_ = 0;
  uint8_t queue_[2] = {0, 0};
  uint8_t ch_ = 0;           // какой вид выдаётся сейчас
  bool retried_ = false;
  bool pillSeen_ = false;
};

extern Dispenser dispenser;

// Обратные вызовы, реализованы в PillDispenser.ino.
void onDispensed(uint8_t ch);       // таблетка выдана
void onDispenseFailed(uint8_t ch);  // датчик не увидел таблетку даже после повтора
