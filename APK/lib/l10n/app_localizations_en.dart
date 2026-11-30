// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PillDispenser';

  @override
  String get tagline => 'Care that never forgets';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get later => 'Later';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get reset => 'Reset';

  @override
  String get reload => 'Reload';

  @override
  String get loading => 'Loading…';

  @override
  String get enabled => 'Enabled';

  @override
  String get onb1Title => 'Peace of mind, every day';

  @override
  String get onb1Body =>
      'Your medication routine, handled. Stay focused on living well while we take care of the rest.';

  @override
  String get onb2Title => 'Never miss a dose';

  @override
  String get onb2Body =>
      'Gentle reminders at just the right moment, and the right dose ready when you are.';

  @override
  String get onb3Title => 'Healthier habits, made simple';

  @override
  String get onb3Body =>
      'See your progress at a glance and build a routine that sticks. Let\'s get started.';

  @override
  String get connectDevice => 'Connect device';

  @override
  String get getStarted => 'Get started';

  @override
  String get bgTitle => 'Reminders are on';

  @override
  String bgNextToday(String name, String time) {
    return 'Next: $name at $time';
  }

  @override
  String bgNextLater(String day, String name, String time) {
    return 'Next: $name on $day at $time';
  }

  @override
  String get reliableTitle => 'Reliable reminders';

  @override
  String get reliableBody =>
      'Let PillDispenser run in the background so reminders reach your dispenser on time, even when the app is closed.';

  @override
  String get reliableOk => 'Background reminders are allowed';

  @override
  String get allow => 'Allow';

  @override
  String get markTakenTitle => 'Did you take it?';

  @override
  String markTakenBody(String name) {
    return 'Mark this dose of $name as taken.';
  }

  @override
  String get markTaken => 'Mark as taken';

  @override
  String get markedTaken => 'Marked as taken';

  @override
  String get addFirstMedicine => 'Add your first medicine';

  @override
  String get addMedicine => 'Add medicine';

  @override
  String get bluetoothOff =>
      'Bluetooth is off. Turn it on to find your dispenser.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get noScheduleYet => 'No schedule yet';

  @override
  String addReminderFor(String name) {
    return 'When should $name be taken?';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navMeds => 'Medicines';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navHistory => 'History';

  @override
  String get navDevice => 'Device';

  @override
  String get connectTitle => 'Connect dispenser';

  @override
  String get connectHint =>
      'Turn on your dispenser and pick it from the list. If you don\'t see it, pair it in your phone\'s Bluetooth settings first.';

  @override
  String get permissionDenied =>
      'Bluetooth permission is needed to find the dispenser.';

  @override
  String get openSettings => 'Settings';

  @override
  String get devicesFound => 'Devices';

  @override
  String get noDevices =>
      'Nothing found. Make sure the dispenser is on and Bluetooth is enabled.';

  @override
  String get classicPaired => 'Classic, paired';

  @override
  String get pairHint => 'Default PIN for HC-05/HC-06 is 1234 or 0000.';

  @override
  String connectedTo(String name) {
    return 'Connected to $name';
  }

  @override
  String connectFailed(String name) {
    return 'Could not connect to $name. Make sure the dispenser is on and nearby.';
  }

  @override
  String get connected => 'Connected';

  @override
  String get connecting => 'Connecting';

  @override
  String get disconnected => 'Offline';

  @override
  String get noDevice => 'No dispenser';

  @override
  String get tapToConnect => 'Tap to connect';

  @override
  String get nextDose => 'Next dose';

  @override
  String get noDosesToday => 'No doses scheduled for today.';

  @override
  String get allDoneToday => 'All done for today.';

  @override
  String get todaysDoses => 'Today';

  @override
  String get addFirstReminder => 'Add your first reminder';

  @override
  String get upcoming => 'Upcoming';

  @override
  String compartment(String slot) {
    return 'Compartment $slot';
  }

  @override
  String get compartmentLabel => 'Compartment';

  @override
  String pillsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pills',
      one: '1 pill',
    );
    return '$_temp0';
  }

  @override
  String pillsFromSlot(int count, String slot) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pills',
      one: '1 pill',
    );
    return '$_temp0 from compartment $slot';
  }

  @override
  String get medsTitle => 'Medicines';

  @override
  String get medsHint =>
      'What is loaded in each compartment. The pill count goes down with every dispensed pill.';

  @override
  String get notSet => 'Not set';

  @override
  String get pillsLeft => 'left';

  @override
  String get lowStock => 'Refill soon';

  @override
  String get medName => 'Name';

  @override
  String get medDosage => 'Dosage';

  @override
  String get medColor => 'Color';

  @override
  String get pillsInCompartment => 'Pills in compartment';

  @override
  String refillPlus(int n) {
    return '+$n';
  }

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get noReminders => 'No reminders yet';

  @override
  String get noRemindersHint =>
      'Add a time, the days and how many pills to give.';

  @override
  String get newReminder => 'New reminder';

  @override
  String get editReminder => 'Edit reminder';

  @override
  String get time => 'Time';

  @override
  String get days => 'Days';

  @override
  String get pillsPerDose => 'Pills per dose';

  @override
  String get pickADay => 'Pick at least one day';

  @override
  String get everyDay => 'Every day';

  @override
  String get weekdays => 'Weekdays';

  @override
  String get weekends => 'Weekends';

  @override
  String get historyTitle => 'History';

  @override
  String get week => '7 days';

  @override
  String get month => '30 days';

  @override
  String get adherence => 'Adherence';

  @override
  String get events => 'Events';

  @override
  String get noEvents => 'No events yet.';

  @override
  String get statusTaken => 'Taken';

  @override
  String get statusMissed => 'Missed';

  @override
  String get statusError => 'Error';

  @override
  String get statusManual => 'Manual';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusPending => 'Waiting';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get deviceTitle => 'Dispenser';

  @override
  String get firmware => 'Firmware';

  @override
  String get battery => 'Battery';

  @override
  String get state => 'State';

  @override
  String get sensor => 'Sensor';

  @override
  String get settings => 'Settings';

  @override
  String get unsaved => 'Unsaved';

  @override
  String get changeDevice => 'Change';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get manualDispense => 'Manual dispense';

  @override
  String get dispense => 'Dispense';

  @override
  String get dispenseConfirmTitle => 'Dispense now?';

  @override
  String dispenseConfirmBody(int count, String slot) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pills',
      one: '1 pill',
    );
    return 'The dispenser will drop $_temp0 from compartment $slot.';
  }

  @override
  String get emergencyStop => 'Emergency stop';

  @override
  String get cancelReminder => 'Cancel reminder';

  @override
  String get testBeep => 'Test beep';

  @override
  String get tools => 'Tools';

  @override
  String get calibration => 'Servo calibration';

  @override
  String get calibrationHint => 'Set angles so exactly one pill drops';

  @override
  String get deviceSettings => 'Device settings';

  @override
  String get deviceSettingsHint => 'Timing, sensor, button mode';

  @override
  String get console => 'Console';

  @override
  String get consoleHint => 'Send raw commands';

  @override
  String get consoleInput => 'Command, e.g. STATUS';

  @override
  String get notConnected => 'Dispenser is not connected';

  @override
  String cmdOk(String command) {
    return '$command: OK';
  }

  @override
  String cmdErr(String command, String message) {
    return '$command: $message';
  }

  @override
  String cmdFailed(String command, String error) {
    return '$command failed: $error';
  }

  @override
  String get currentAngle => 'Current angle';

  @override
  String get calRestTitle => 'Rest position';

  @override
  String get calRestBody =>
      'Move the servo to rest. If the mechanism is not closed there, nudge it and save the rest angle.';

  @override
  String get calGoRest => 'Go to rest';

  @override
  String get calSetRest => 'Save as rest';

  @override
  String get calATitle => 'Angle for compartment A';

  @override
  String get calABody =>
      'Load pills into A. Move towards A in small steps until exactly one pill drops.';

  @override
  String get calSetA => 'Save as angle A';

  @override
  String get calBTitle => 'Angle for compartment B';

  @override
  String get calBBody =>
      'Load pills into B. Move the other way in small steps until exactly one pill drops.';

  @override
  String get calSetB => 'Save as angle B';

  @override
  String get calTestTitle => 'Test';

  @override
  String get calTestBody => 'Dispense five of each. Exactly five should drop.';

  @override
  String get calTuneTips =>
      'Sometimes nothing drops: raise Hold, move the angle 2–3° further.\nTwo drop: move the angle closer to rest, raise Speed.\nThe second pill fails: raise Pause.\nServo hums at the end: back off 2–3°.';

  @override
  String get calSaveTitle => 'Save';

  @override
  String get calSaveBody =>
      'Write the settings to the dispenser\'s memory, otherwise they are lost on power off.';

  @override
  String get calSaved => 'Calibration saved';

  @override
  String get saveToDevice => 'Save to dispenser';

  @override
  String get timing => 'Timing';

  @override
  String get angles => 'Angles';

  @override
  String get behaviour => 'Behaviour';

  @override
  String get setHold => 'Hold at drop angle';

  @override
  String get setPause => 'Pause between pills';

  @override
  String get setSpeed => 'Servo speed (higher is slower)';

  @override
  String get setTimeout => 'Missed after';

  @override
  String get setRest => 'Rest angle';

  @override
  String get setA => 'Angle A';

  @override
  String get setB => 'Angle B';

  @override
  String get setVerify => 'Check with sensor';

  @override
  String get setVerifyHint =>
      'Retry once if the sensor sees no pill, then report an error';

  @override
  String get setButton => 'Button dispenses any time';

  @override
  String get setButtonHint =>
      'Off: the button only confirms reminders (recommended)';

  @override
  String outOfRange(String key, int max, int min) {
    return '$key must be $min–$max';
  }

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get factoryReset => 'Factory reset';

  @override
  String get factoryResetBody =>
      'Restore default angles and timing on the dispenser? Calibration will be lost after saving.';

  @override
  String get appSettings => 'Settings';

  @override
  String get general => 'General';

  @override
  String get notifications => 'Notifications';

  @override
  String get theme => 'Theme';

  @override
  String get themeDarkOnly => 'Light theme is coming later';

  @override
  String get dark => 'Dark';

  @override
  String get bleUuids => 'BLE module UUIDs';

  @override
  String get bleUuidsHint =>
      'Most HM-10 style modules use FFE0 / FFE1. Change only if your module differs.';

  @override
  String get bleService => 'Service';

  @override
  String get bleChar => 'Characteristic';

  @override
  String get forgetDevice => 'Forget dispenser';

  @override
  String get deviceForgotten => 'Dispenser forgotten';

  @override
  String get disclaimer => 'Student prototype, not a certified medical device.';

  @override
  String get notifyTimeTitle => 'Time for your medicine';

  @override
  String notifyTimeBody(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pills',
      one: '1 pill',
    );
    return '$name: $_temp0. Press the button on the dispenser.';
  }

  @override
  String get notifyOfflineTitle => 'Dispenser offline';

  @override
  String notifyOfflineBody(String name) {
    return 'Could not send the reminder for $name. Take your dose manually.';
  }

  @override
  String get notifyMissedTitle => 'Dose missed';

  @override
  String notifyMissedBody(String slot) {
    return 'The reminder for compartment $slot was not confirmed.';
  }

  @override
  String get notifyErrorTitle => 'Dispenser error';

  @override
  String notifyErrorBody(String code, String slot) {
    return '$code in compartment $slot. Check the pills.';
  }
}
