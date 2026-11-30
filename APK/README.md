# PillDispenser — Android app

Companion app for the PillDispenser firmware 0.1.0 (Flutter, Android only).

## Build

Requires Flutter stable, JDK 17 and Android SDK with platform `android-37`.

```powershell
flutter pub get
dart run build_runner build   # drift database code (lib/core/db/database.g.dart)
flutter test
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```

Smaller per-device APKs: `flutter build apk --release --split-per-abi`.

## What it does (stage 1, works with firmware 0.1.0)

- Onboarding, then straight to the app (no account, data stays on the phone).
- Connects to the dispenser over **Bluetooth Classic SPP** (HC-05/HC-06, paired in Android settings) or **BLE UART** (HM-10 style, service `FFE0`, characteristic `FFE1`, configurable in Settings). Remembers the device and reconnects.
- Medicines in compartments A and B: name, dosage, color, pills left.
- Schedule: time, weekdays, 1–5 pills. At the time the app sends `REMIND`, shows a notification and logs the outcome from `EVT DISPENSED / MISSED / ERROR`.
- History with adherence for 7 / 30 days.
- Manual dispense with confirmation, emergency `STOP`, cancel reminder, test beep.
- Servo calibration wizard (`REST` → angle A → angle B → test 5 each → `SAVE`).
- Device settings (`SET HOLD/PAUSE/SPEED/TIMEOUT/REST/A/B/VERIFY/BUTTON`, `SAVE`, `LOAD`, `RESET`).
- Raw command console.

**Limitation:** the firmware has no clock, so reminders are sent by the phone while the app process is alive. A foreground service for background operation is the next step.

## Layout

```
lib/
├── core/
│   ├── protocol/   line assembly, command queue (OK/ERR + EVT), STATUS parser
│   ├── transport/  DeviceTransport: ClassicTransport, BleTransport
│   ├── db/         drift: medications, schedules, dose_logs
│   ├── theme/      AppColors (ThemeExtension) + ThemeData
│   └── router.dart go_router, bottom navigation shell
├── features/       onboarding, home, meds, schedule (+ ReminderService), history, device, settings
└── l10n/           app_en.arb (all UI strings)
```
