import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Material Pomodoro'**
  String get appTitle;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get accentRed;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @interfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get interfaceLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @shortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short Break'**
  String get shortBreak;

  /// No description provided for @longBreak.
  ///
  /// In en, this message translates to:
  /// **'Long Break'**
  String get longBreak;

  /// No description provided for @phaseFinished.
  ///
  /// In en, this message translates to:
  /// **'Phase finished'**
  String get phaseFinished;

  /// No description provided for @resetCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset cycle?'**
  String get resetCycleTitle;

  /// No description provided for @resetCycleMessage.
  ///
  /// In en, this message translates to:
  /// **'The current Pomodoro cycle will be reset.'**
  String get resetCycleMessage;

  /// No description provided for @skipPhaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip phase?'**
  String get skipPhaseTitle;

  /// No description provided for @skipPhaseMessage.
  ///
  /// In en, this message translates to:
  /// **'The timer will move to the next phase.'**
  String get skipPhaseMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @workDuration.
  ///
  /// In en, this message translates to:
  /// **'Work duration'**
  String get workDuration;

  /// No description provided for @shortBreakDuration.
  ///
  /// In en, this message translates to:
  /// **'Short break duration'**
  String get shortBreakDuration;

  /// No description provided for @longBreakDuration.
  ///
  /// In en, this message translates to:
  /// **'Long break duration'**
  String get longBreakDuration;

  /// No description provided for @sessionsBeforeLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Sessions before long break'**
  String get sessionsBeforeLongBreak;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesShort;

  /// No description provided for @timerRunningWarning.
  ///
  /// In en, this message translates to:
  /// **'Pause the timer to change these settings.'**
  String get timerRunningWarning;

  /// No description provided for @resetToDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get resetToDefaults;

  /// No description provided for @resetToDefaultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset timer settings?'**
  String get resetToDefaultsTitle;

  /// No description provided for @resetToDefaultsMessage.
  ///
  /// In en, this message translates to:
  /// **'All durations and the session count will be restored to their default values.'**
  String get resetToDefaultsMessage;

  /// No description provided for @notificationChannelOngoingName.
  ///
  /// In en, this message translates to:
  /// **'Active timer'**
  String get notificationChannelOngoingName;

  /// No description provided for @notificationChannelOngoingDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows the remaining time while the Pomodoro timer is running.'**
  String get notificationChannelOngoingDesc;

  /// No description provided for @notificationChannelAlertsName.
  ///
  /// In en, this message translates to:
  /// **'Timer alerts'**
  String get notificationChannelAlertsName;

  /// No description provided for @notificationChannelAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'Notifies when a focus session or break finishes.'**
  String get notificationChannelAlertsDesc;

  /// No description provided for @notificationDefaultAction.
  ///
  /// In en, this message translates to:
  /// **'Open timer'**
  String get notificationDefaultAction;

  /// No description provided for @notificationPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get notificationPaused;

  /// No description provided for @notificationWorkFinishedBody.
  ///
  /// In en, this message translates to:
  /// **'Time for a short break.'**
  String get notificationWorkFinishedBody;

  /// No description provided for @notificationWorkFinishedLongBreakBody.
  ///
  /// In en, this message translates to:
  /// **'Time for a long break.'**
  String get notificationWorkFinishedLongBreakBody;

  /// No description provided for @notificationBreakFinishedBody.
  ///
  /// In en, this message translates to:
  /// **'Time to get back to work.'**
  String get notificationBreakFinishedBody;

  /// No description provided for @notificationRunningShortBreakNext.
  ///
  /// In en, this message translates to:
  /// **'Next: Short break'**
  String get notificationRunningShortBreakNext;

  /// No description provided for @notificationRunningLongBreakNext.
  ///
  /// In en, this message translates to:
  /// **'Next: Long break'**
  String get notificationRunningLongBreakNext;

  /// No description provided for @notificationRunningWorkNext.
  ///
  /// In en, this message translates to:
  /// **'Next: Work'**
  String get notificationRunningWorkNext;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
