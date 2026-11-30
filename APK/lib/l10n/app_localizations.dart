import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'PillDispenser'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Care that never forgets'**
  String get tagline;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @onb1Title.
  ///
  /// In en, this message translates to:
  /// **'Peace of mind, every day'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In en, this message translates to:
  /// **'Your medication routine, handled. Stay focused on living well while we take care of the rest.'**
  String get onb1Body;

  /// No description provided for @onb2Title.
  ///
  /// In en, this message translates to:
  /// **'Never miss a dose'**
  String get onb2Title;

  /// No description provided for @onb2Body.
  ///
  /// In en, this message translates to:
  /// **'Gentle reminders at just the right moment, and the right dose ready when you are.'**
  String get onb2Body;

  /// No description provided for @onb3Title.
  ///
  /// In en, this message translates to:
  /// **'Healthier habits, made simple'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In en, this message translates to:
  /// **'See your progress at a glance and build a routine that sticks. Let\'s get started.'**
  String get onb3Body;

  /// No description provided for @connectDevice.
  ///
  /// In en, this message translates to:
  /// **'Connect device'**
  String get connectDevice;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @bgTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders are on'**
  String get bgTitle;

  /// No description provided for @bgNextToday.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} at {time}'**
  String bgNextToday(String name, String time);

  /// No description provided for @bgNextLater.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} on {day} at {time}'**
  String bgNextLater(String day, String name, String time);

  /// No description provided for @reliableTitle.
  ///
  /// In en, this message translates to:
  /// **'Reliable reminders'**
  String get reliableTitle;

  /// No description provided for @reliableBody.
  ///
  /// In en, this message translates to:
  /// **'Let PillDispenser run in the background so reminders reach your dispenser on time, even when the app is closed.'**
  String get reliableBody;

  /// No description provided for @reliableOk.
  ///
  /// In en, this message translates to:
  /// **'Background reminders are allowed'**
  String get reliableOk;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @markTakenTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you take it?'**
  String get markTakenTitle;

  /// No description provided for @markTakenBody.
  ///
  /// In en, this message translates to:
  /// **'Mark this dose of {name} as taken.'**
  String markTakenBody(String name);

  /// No description provided for @markTaken.
  ///
  /// In en, this message translates to:
  /// **'Mark as taken'**
  String get markTaken;

  /// No description provided for @markedTaken.
  ///
  /// In en, this message translates to:
  /// **'Marked as taken'**
  String get markedTaken;

  /// No description provided for @addFirstMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add your first medicine'**
  String get addFirstMedicine;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get addMedicine;

  /// No description provided for @bluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off. Turn it on to find your dispenser.'**
  String get bluetoothOff;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @noScheduleYet.
  ///
  /// In en, this message translates to:
  /// **'No schedule yet'**
  String get noScheduleYet;

  /// No description provided for @addReminderFor.
  ///
  /// In en, this message translates to:
  /// **'When should {name} be taken?'**
  String addReminderFor(String name);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMeds.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get navMeds;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get navDevice;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect dispenser'**
  String get connectTitle;

  /// No description provided for @connectHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on your dispenser and pick it from the list. If you don\'t see it, pair it in your phone\'s Bluetooth settings first.'**
  String get connectHint;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission is needed to find the dispenser.'**
  String get permissionDenied;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// No description provided for @devicesFound.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesFound;

  /// No description provided for @noDevices.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Make sure the dispenser is on and Bluetooth is enabled.'**
  String get noDevices;

  /// No description provided for @classicPaired.
  ///
  /// In en, this message translates to:
  /// **'Classic, paired'**
  String get classicPaired;

  /// No description provided for @pairHint.
  ///
  /// In en, this message translates to:
  /// **'Default PIN for HC-05/HC-06 is 1234 or 0000.'**
  String get pairHint;

  /// No description provided for @connectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String connectedTo(String name);

  /// No description provided for @connectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to {name}. Make sure the dispenser is on and nearby.'**
  String connectFailed(String name);

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get connecting;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get disconnected;

  /// No description provided for @noDevice.
  ///
  /// In en, this message translates to:
  /// **'No dispenser'**
  String get noDevice;

  /// No description provided for @tapToConnect.
  ///
  /// In en, this message translates to:
  /// **'Tap to connect'**
  String get tapToConnect;

  /// No description provided for @nextDose.
  ///
  /// In en, this message translates to:
  /// **'Next dose'**
  String get nextDose;

  /// No description provided for @noDosesToday.
  ///
  /// In en, this message translates to:
  /// **'No doses scheduled for today.'**
  String get noDosesToday;

  /// No description provided for @allDoneToday.
  ///
  /// In en, this message translates to:
  /// **'All done for today.'**
  String get allDoneToday;

  /// No description provided for @todaysDoses.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaysDoses;

  /// No description provided for @addFirstReminder.
  ///
  /// In en, this message translates to:
  /// **'Add your first reminder'**
  String get addFirstReminder;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @compartment.
  ///
  /// In en, this message translates to:
  /// **'Compartment {slot}'**
  String compartment(String slot);

  /// No description provided for @compartmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Compartment'**
  String get compartmentLabel;

  /// No description provided for @pillsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pill} other{{count} pills}}'**
  String pillsCount(int count);

  /// No description provided for @pillsFromSlot.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pill} other{{count} pills}} from compartment {slot}'**
  String pillsFromSlot(int count, String slot);

  /// No description provided for @medsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medsTitle;

  /// No description provided for @medsHint.
  ///
  /// In en, this message translates to:
  /// **'What is loaded in each compartment. The pill count goes down with every dispensed pill.'**
  String get medsHint;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @pillsLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get pillsLeft;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Refill soon'**
  String get lowStock;

  /// No description provided for @medName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get medName;

  /// No description provided for @medDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get medDosage;

  /// No description provided for @medColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get medColor;

  /// No description provided for @pillsInCompartment.
  ///
  /// In en, this message translates to:
  /// **'Pills in compartment'**
  String get pillsInCompartment;

  /// No description provided for @refillPlus.
  ///
  /// In en, this message translates to:
  /// **'+{n}'**
  String refillPlus(int n);

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleTitle;

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get noReminders;

  /// No description provided for @noRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Add a time, the days and how many pills to give.'**
  String get noRemindersHint;

  /// No description provided for @newReminder.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get newReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminder;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @pillsPerDose.
  ///
  /// In en, this message translates to:
  /// **'Pills per dose'**
  String get pillsPerDose;

  /// No description provided for @pickADay.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day'**
  String get pickADay;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @weekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get weekdays;

  /// No description provided for @weekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get weekends;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get month;

  /// No description provided for @adherence.
  ///
  /// In en, this message translates to:
  /// **'Adherence'**
  String get adherence;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @noEvents.
  ///
  /// In en, this message translates to:
  /// **'No events yet.'**
  String get noEvents;

  /// No description provided for @statusTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get statusTaken;

  /// No description provided for @statusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusMissed;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get statusError;

  /// No description provided for @statusManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get statusManual;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusPending;

  /// No description provided for @statusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get statusSkipped;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispenser'**
  String get deviceTitle;

  /// No description provided for @firmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get firmware;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @sensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get sensor;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @unsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved'**
  String get unsaved;

  /// No description provided for @changeDevice.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeDevice;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @manualDispense.
  ///
  /// In en, this message translates to:
  /// **'Manual dispense'**
  String get manualDispense;

  /// No description provided for @dispense.
  ///
  /// In en, this message translates to:
  /// **'Dispense'**
  String get dispense;

  /// No description provided for @dispenseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispense now?'**
  String get dispenseConfirmTitle;

  /// No description provided for @dispenseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The dispenser will drop {count, plural, =1{1 pill} other{{count} pills}} from compartment {slot}.'**
  String dispenseConfirmBody(int count, String slot);

  /// No description provided for @emergencyStop.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop'**
  String get emergencyStop;

  /// No description provided for @cancelReminder.
  ///
  /// In en, this message translates to:
  /// **'Cancel reminder'**
  String get cancelReminder;

  /// No description provided for @testBeep.
  ///
  /// In en, this message translates to:
  /// **'Test beep'**
  String get testBeep;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @calibration.
  ///
  /// In en, this message translates to:
  /// **'Servo calibration'**
  String get calibration;

  /// No description provided for @calibrationHint.
  ///
  /// In en, this message translates to:
  /// **'Set angles so exactly one pill drops'**
  String get calibrationHint;

  /// No description provided for @deviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Device settings'**
  String get deviceSettings;

  /// No description provided for @deviceSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Timing, sensor, button mode'**
  String get deviceSettingsHint;

  /// No description provided for @console.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get console;

  /// No description provided for @consoleHint.
  ///
  /// In en, this message translates to:
  /// **'Send raw commands'**
  String get consoleHint;

  /// No description provided for @consoleInput.
  ///
  /// In en, this message translates to:
  /// **'Command, e.g. STATUS'**
  String get consoleInput;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Dispenser is not connected'**
  String get notConnected;

  /// No description provided for @cmdOk.
  ///
  /// In en, this message translates to:
  /// **'{command}: OK'**
  String cmdOk(String command);

  /// No description provided for @cmdErr.
  ///
  /// In en, this message translates to:
  /// **'{command}: {message}'**
  String cmdErr(String command, String message);

  /// No description provided for @cmdFailed.
  ///
  /// In en, this message translates to:
  /// **'{command} failed: {error}'**
  String cmdFailed(String command, String error);

  /// No description provided for @currentAngle.
  ///
  /// In en, this message translates to:
  /// **'Current angle'**
  String get currentAngle;

  /// No description provided for @calRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest position'**
  String get calRestTitle;

  /// No description provided for @calRestBody.
  ///
  /// In en, this message translates to:
  /// **'Move the servo to rest. If the mechanism is not closed there, nudge it and save the rest angle.'**
  String get calRestBody;

  /// No description provided for @calGoRest.
  ///
  /// In en, this message translates to:
  /// **'Go to rest'**
  String get calGoRest;

  /// No description provided for @calSetRest.
  ///
  /// In en, this message translates to:
  /// **'Save as rest'**
  String get calSetRest;

  /// No description provided for @calATitle.
  ///
  /// In en, this message translates to:
  /// **'Angle for compartment A'**
  String get calATitle;

  /// No description provided for @calABody.
  ///
  /// In en, this message translates to:
  /// **'Load pills into A. Move towards A in small steps until exactly one pill drops.'**
  String get calABody;

  /// No description provided for @calSetA.
  ///
  /// In en, this message translates to:
  /// **'Save as angle A'**
  String get calSetA;

  /// No description provided for @calBTitle.
  ///
  /// In en, this message translates to:
  /// **'Angle for compartment B'**
  String get calBTitle;

  /// No description provided for @calBBody.
  ///
  /// In en, this message translates to:
  /// **'Load pills into B. Move the other way in small steps until exactly one pill drops.'**
  String get calBBody;

  /// No description provided for @calSetB.
  ///
  /// In en, this message translates to:
  /// **'Save as angle B'**
  String get calSetB;

  /// No description provided for @calTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get calTestTitle;

  /// No description provided for @calTestBody.
  ///
  /// In en, this message translates to:
  /// **'Dispense five of each. Exactly five should drop.'**
  String get calTestBody;

  /// No description provided for @calTuneTips.
  ///
  /// In en, this message translates to:
  /// **'Sometimes nothing drops: raise Hold, move the angle 2–3° further.\nTwo drop: move the angle closer to rest, raise Speed.\nThe second pill fails: raise Pause.\nServo hums at the end: back off 2–3°.'**
  String get calTuneTips;

  /// No description provided for @calSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get calSaveTitle;

  /// No description provided for @calSaveBody.
  ///
  /// In en, this message translates to:
  /// **'Write the settings to the dispenser\'s memory, otherwise they are lost on power off.'**
  String get calSaveBody;

  /// No description provided for @calSaved.
  ///
  /// In en, this message translates to:
  /// **'Calibration saved'**
  String get calSaved;

  /// No description provided for @saveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to dispenser'**
  String get saveToDevice;

  /// No description provided for @timing.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get timing;

  /// No description provided for @angles.
  ///
  /// In en, this message translates to:
  /// **'Angles'**
  String get angles;

  /// No description provided for @behaviour.
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get behaviour;

  /// No description provided for @setHold.
  ///
  /// In en, this message translates to:
  /// **'Hold at drop angle'**
  String get setHold;

  /// No description provided for @setPause.
  ///
  /// In en, this message translates to:
  /// **'Pause between pills'**
  String get setPause;

  /// No description provided for @setSpeed.
  ///
  /// In en, this message translates to:
  /// **'Servo speed (higher is slower)'**
  String get setSpeed;

  /// No description provided for @setTimeout.
  ///
  /// In en, this message translates to:
  /// **'Missed after'**
  String get setTimeout;

  /// No description provided for @setRest.
  ///
  /// In en, this message translates to:
  /// **'Rest angle'**
  String get setRest;

  /// No description provided for @setA.
  ///
  /// In en, this message translates to:
  /// **'Angle A'**
  String get setA;

  /// No description provided for @setB.
  ///
  /// In en, this message translates to:
  /// **'Angle B'**
  String get setB;

  /// No description provided for @setVerify.
  ///
  /// In en, this message translates to:
  /// **'Check with sensor'**
  String get setVerify;

  /// No description provided for @setVerifyHint.
  ///
  /// In en, this message translates to:
  /// **'Retry once if the sensor sees no pill, then report an error'**
  String get setVerifyHint;

  /// No description provided for @setButton.
  ///
  /// In en, this message translates to:
  /// **'Button dispenses any time'**
  String get setButton;

  /// No description provided for @setButtonHint.
  ///
  /// In en, this message translates to:
  /// **'Off: the button only confirms reminders (recommended)'**
  String get setButtonHint;

  /// No description provided for @outOfRange.
  ///
  /// In en, this message translates to:
  /// **'{key} must be {min}–{max}'**
  String outOfRange(String key, int max, int min);

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @factoryReset.
  ///
  /// In en, this message translates to:
  /// **'Factory reset'**
  String get factoryReset;

  /// No description provided for @factoryResetBody.
  ///
  /// In en, this message translates to:
  /// **'Restore default angles and timing on the dispenser? Calibration will be lost after saving.'**
  String get factoryResetBody;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get appSettings;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDarkOnly.
  ///
  /// In en, this message translates to:
  /// **'Light theme is coming later'**
  String get themeDarkOnly;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @bleUuids.
  ///
  /// In en, this message translates to:
  /// **'BLE module UUIDs'**
  String get bleUuids;

  /// No description provided for @bleUuidsHint.
  ///
  /// In en, this message translates to:
  /// **'Most HM-10 style modules use FFE0 / FFE1. Change only if your module differs.'**
  String get bleUuidsHint;

  /// No description provided for @bleService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get bleService;

  /// No description provided for @bleChar.
  ///
  /// In en, this message translates to:
  /// **'Characteristic'**
  String get bleChar;

  /// No description provided for @forgetDevice.
  ///
  /// In en, this message translates to:
  /// **'Forget dispenser'**
  String get forgetDevice;

  /// No description provided for @deviceForgotten.
  ///
  /// In en, this message translates to:
  /// **'Dispenser forgotten'**
  String get deviceForgotten;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Student prototype, not a certified medical device.'**
  String get disclaimer;

  /// No description provided for @notifyTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for your medicine'**
  String get notifyTimeTitle;

  /// No description provided for @notifyTimeBody.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count, plural, =1{1 pill} other{{count} pills}}. Press the button on the dispenser.'**
  String notifyTimeBody(int count, String name);

  /// No description provided for @notifyOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispenser offline'**
  String get notifyOfflineTitle;

  /// No description provided for @notifyOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reminder for {name}. Take your dose manually.'**
  String notifyOfflineBody(String name);

  /// No description provided for @notifyMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose missed'**
  String get notifyMissedTitle;

  /// No description provided for @notifyMissedBody.
  ///
  /// In en, this message translates to:
  /// **'The reminder for compartment {slot} was not confirmed.'**
  String notifyMissedBody(String slot);

  /// No description provided for @notifyErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispenser error'**
  String get notifyErrorTitle;

  /// No description provided for @notifyErrorBody.
  ///
  /// In en, this message translates to:
  /// **'{code} in compartment {slot}. Check the pills.'**
  String notifyErrorBody(String code, String slot);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
