import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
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
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Speak your day. We organize it.'**
  String get appTagline;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get actionGotIt;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @splashWakeUp.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get splashWakeUp;

  /// No description provided for @splashSpeakYourDay.
  ///
  /// In en, this message translates to:
  /// **'Speak your day'**
  String get splashSpeakYourDay;

  /// No description provided for @splashGetItDone.
  ///
  /// In en, this message translates to:
  /// **'Get it done'**
  String get splashGetItDone;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Rise. Speak. Done.'**
  String get splashTagline;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authName;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authNoAccount;

  /// No description provided for @authTryAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Try as guest'**
  String get authTryAsGuest;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetTitle;

  /// No description provided for @authResetBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to receive a password reset link.'**
  String get authResetBody;

  /// No description provided for @authResetSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get authResetSend;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent! Check your email.'**
  String get authResetSent;

  /// No description provided for @authErrorName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get authErrorName;

  /// No description provided for @authErrorEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authErrorEmail;

  /// No description provided for @authErrorPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authErrorPassword;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}!'**
  String homeGreeting(String greeting, String name);

  /// No description provided for @homeProgressDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get homeProgressDone;

  /// No description provided for @homeBlankCanvas.
  ///
  /// In en, this message translates to:
  /// **'Your day is a blank canvas.'**
  String get homeBlankCanvas;

  /// No description provided for @homeAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done — amazing work today! 🎉'**
  String get homeAllDone;

  /// No description provided for @homeTasksLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task left to conquer.} other{{count} tasks left to conquer.}}'**
  String homeTasksLeft(int count);

  /// No description provided for @homeQuickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Or type your task here...'**
  String get homeQuickAddHint;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks for today yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and tell me what you need to do today — I\'ll turn it into a plan.'**
  String get homeEmptyBody;

  /// No description provided for @homeSectionTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get homeSectionTodo;

  /// No description provided for @homeSectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get homeSectionCompleted;

  /// No description provided for @homeSectionCarriedOver.
  ///
  /// In en, this message translates to:
  /// **'Carried over'**
  String get homeSectionCarriedOver;

  /// No description provided for @homeMoveToToday.
  ///
  /// In en, this message translates to:
  /// **'Move to today'**
  String get homeMoveToToday;

  /// No description provided for @homeStreakYesterday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You conquered 1 task yesterday.} other{You conquered {count} tasks yesterday.}}'**
  String homeStreakYesterday(int count);

  /// No description provided for @homeStreakDontBreak.
  ///
  /// In en, this message translates to:
  /// **'Don\'t break the streak!'**
  String get homeStreakDontBreak;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Speak your day'**
  String get voiceTitle;

  /// No description provided for @voiceReady.
  ///
  /// In en, this message translates to:
  /// **'Ready when you are'**
  String get voiceReady;

  /// No description provided for @voiceReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Just speak naturally — English, Arabic, or a mix. It figures out the language automatically.'**
  String get voiceReadyBody;

  /// No description provided for @voiceLanguagePill.
  ///
  /// In en, this message translates to:
  /// **'🌐 English · العربية · a mix'**
  String get voiceLanguagePill;

  /// No description provided for @voiceTapToFinish.
  ///
  /// In en, this message translates to:
  /// **'Tap to finish'**
  String get voiceTapToFinish;

  /// No description provided for @voiceTapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get voiceTapToStart;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak in English, Arabic, or both.'**
  String get voiceListening;

  /// No description provided for @voiceProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Turning your words into a plan…'**
  String get voiceProcessingTitle;

  /// No description provided for @voiceProcessingBody.
  ///
  /// In en, this message translates to:
  /// **'Transcribing, sorting, scheduling and prioritizing.'**
  String get voiceProcessingBody;

  /// No description provided for @voiceScopeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get voiceScopeToday;

  /// No description provided for @voiceScopeWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get voiceScopeWeek;

  /// No description provided for @voiceQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved offline — tap to plan} other{{count} saved offline — tap to plan}}'**
  String voiceQueuedOffline(int count);

  /// No description provided for @voiceErrorMic.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required to capture your tasks.'**
  String get voiceErrorMic;

  /// No description provided for @voiceSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection — saved. I\'ll plan it when you\'re back online.'**
  String get voiceSavedOffline;

  /// No description provided for @voiceStillOffline.
  ///
  /// In en, this message translates to:
  /// **'Still can\'t connect — kept your recording saved.'**
  String get voiceStillOffline;

  /// No description provided for @errorDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'RiseList\'s AI has hit its daily limit for everyone.\n\nIt resets at midnight — nothing is wrong with your recording.'**
  String get errorDailyLimit;

  /// No description provided for @errorBurst.
  ///
  /// In en, this message translates to:
  /// **'That was quick! Give it a few seconds and try again.'**
  String get errorBurst;

  /// No description provided for @errorTruncated.
  ///
  /// In en, this message translates to:
  /// **'That was a lot in one go.\n\nTry splitting it into two shorter recordings.'**
  String get errorTruncated;

  /// No description provided for @errorTooLong.
  ///
  /// In en, this message translates to:
  /// **'That recording is too long.\n\nTry keeping it to a few minutes at a time.'**
  String get errorTooLong;

  /// No description provided for @errorSignIn.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to use AI planning.'**
  String get errorSignIn;

  /// No description provided for @errorBusy.
  ///
  /// In en, this message translates to:
  /// **'The AI service is busy right now.\n\nTry again in a moment.'**
  String get errorBusy;

  /// No description provided for @errorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI planning is unavailable in this build.'**
  String get errorUnavailable;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t process your tasks.\n\nCheck your connection and try again.'**
  String get errorGeneric;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your day'**
  String get reviewTitle;

  /// No description provided for @reviewFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{I found 1 task. Tweak anything, then confirm.} other{I found {count} tasks. Tweak anything, then confirm.}}'**
  String reviewFound(int count);

  /// No description provided for @reviewAddTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 task} other{Add {count} tasks}}'**
  String reviewAddTasks(int count);

  /// No description provided for @reviewSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get reviewSaving;

  /// No description provided for @reviewSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set time'**
  String get reviewSetTime;

  /// No description provided for @reviewAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task added to your day 🎯} other{{count} tasks added to your day 🎯}}'**
  String reviewAdded(int count);

  /// No description provided for @reviewSpoken.
  ///
  /// In en, this message translates to:
  /// **'Got it! I\'ve organized {count} tasks for you.'**
  String reviewSpoken(int count);

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGuestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get settingsGuestAccount;

  /// No description provided for @settingsStreakPill.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day streak} other{{count}-day streak}}'**
  String settingsStreakPill(int count);

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsSectionReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders & motivation'**
  String get settingsSectionReminders;

  /// No description provided for @settingsTaskReminders.
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get settingsTaskReminders;

  /// No description provided for @settingsTaskRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'Get nudged before each task'**
  String get settingsTaskRemindersBody;

  /// No description provided for @settingsRemindBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind me before'**
  String get settingsRemindBefore;

  /// No description provided for @settingsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String settingsMinutes(int count);

  /// No description provided for @settingsMorningBriefing.
  ///
  /// In en, this message translates to:
  /// **'Morning briefing'**
  String get settingsMorningBriefing;

  /// No description provided for @settingsMorningBriefingBody.
  ///
  /// In en, this message translates to:
  /// **'Daily at {time}'**
  String settingsMorningBriefingBody(String time);

  /// No description provided for @settingsBriefingTime.
  ///
  /// In en, this message translates to:
  /// **'Briefing time'**
  String get settingsBriefingTime;

  /// No description provided for @settingsEncouraging.
  ///
  /// In en, this message translates to:
  /// **'Encouraging messages'**
  String get settingsEncouraging;

  /// No description provided for @settingsSectionCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get settingsSectionCategories;

  /// No description provided for @settingsAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get settingsAddCategory;

  /// No description provided for @settingsNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get settingsNewCategory;

  /// No description provided for @settingsCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fitness'**
  String get settingsCategoryHint;

  /// No description provided for @settingsSectionRoutines.
  ///
  /// In en, this message translates to:
  /// **'Smart routines'**
  String get settingsSectionRoutines;

  /// No description provided for @settingsRoutinesHelp.
  ///
  /// In en, this message translates to:
  /// **'Say \"start [routine name]\" to auto-create these tasks.'**
  String get settingsRoutinesHelp;

  /// No description provided for @settingsAddRoutine.
  ///
  /// In en, this message translates to:
  /// **'Add routine'**
  String get settingsAddRoutine;

  /// No description provided for @settingsSectionAi.
  ///
  /// In en, this message translates to:
  /// **'AI & extras'**
  String get settingsSectionAi;

  /// No description provided for @settingsWidgetCustomization.
  ///
  /// In en, this message translates to:
  /// **'Widget customization'**
  String get settingsWidgetCustomization;

  /// No description provided for @settingsWidgetCustomizationBody.
  ///
  /// In en, this message translates to:
  /// **'Change colors, styles, and data scope'**
  String get settingsWidgetCustomizationBody;

  /// No description provided for @settingsVoicePlanning.
  ///
  /// In en, this message translates to:
  /// **'Voice planning'**
  String get settingsVoicePlanning;

  /// No description provided for @settingsVoicePlanningToday.
  ///
  /// In en, this message translates to:
  /// **'Voice planning today'**
  String get settingsVoicePlanningToday;

  /// No description provided for @settingsAllowanceChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your allowance…'**
  String get settingsAllowanceChecking;

  /// No description provided for @settingsAllowanceError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your allowance.'**
  String get settingsAllowanceError;

  /// No description provided for @settingsAllowanceUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited with Pro'**
  String get settingsAllowanceUnlimited;

  /// No description provided for @settingsAllowanceUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} / {total} min'**
  String settingsAllowanceUsed(int used, int total);

  /// No description provided for @settingsAllowanceResets.
  ///
  /// In en, this message translates to:
  /// **'Resets at midnight.'**
  String get settingsAllowanceResets;

  /// No description provided for @settingsAllowanceLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} min left — resets at midnight.'**
  String settingsAllowanceLeft(int count);

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get settingsDeleteTitle;

  /// No description provided for @settingsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and ALL your tasks, categories and settings. This cannot be undone.'**
  String get settingsDeleteBody;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get settingsDeleteConfirm;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s planning time'**
  String get paywallTitle;

  /// No description provided for @paywallBody.
  ///
  /// In en, this message translates to:
  /// **'Free includes {minutes} minutes of voice planning a day, and it resets at midnight.'**
  String paywallBody(int minutes);

  /// No description provided for @paywallProTitle.
  ///
  /// In en, this message translates to:
  /// **'RiseList Pro'**
  String get paywallProTitle;

  /// No description provided for @paywallProBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes of voice planning a day — about an hour of talking. Plus priority support. Cancel anytime.'**
  String paywallProBody(int minutes);

  /// No description provided for @paywallGoPro.
  ///
  /// In en, this message translates to:
  /// **'Go Pro'**
  String get paywallGoPro;

  /// No description provided for @paywallSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro is launching soon'**
  String get paywallSoonTitle;

  /// No description provided for @paywallSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions aren\'t live yet. Your free planning time resets at midnight — see you tomorrow morning.'**
  String get paywallSoonBody;

  /// No description provided for @paywallWhyLimit.
  ///
  /// In en, this message translates to:
  /// **'Why is there a limit? Every voice plan costs real money to run. The daily allowance keeps RiseList free for everyone.'**
  String get paywallWhyLimit;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarAiReschedule.
  ///
  /// In en, this message translates to:
  /// **'AI reschedule'**
  String get calendarAiReschedule;

  /// No description provided for @calendarRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Tasks rescheduled successfully!'**
  String get calendarRescheduled;

  /// No description provided for @calendarNothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled'**
  String get calendarNothingScheduled;

  /// No description provided for @calendarNothingScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'No tasks planned for this day.'**
  String get calendarNothingScheduledBody;

  /// No description provided for @journalRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get journalRestDay;

  /// No description provided for @journalSolidEffort.
  ///
  /// In en, this message translates to:
  /// **'Solid effort'**
  String get journalSolidEffort;

  /// No description provided for @journalGreatProgress.
  ///
  /// In en, this message translates to:
  /// **'Great progress'**
  String get journalGreatProgress;

  /// No description provided for @journalLegendaryDay.
  ///
  /// In en, this message translates to:
  /// **'Legendary day'**
  String get journalLegendaryDay;

  /// No description provided for @journalTasksWon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task won} other{{count} tasks won}}'**
  String journalTasksWon(int count);

  /// No description provided for @journalWins.
  ///
  /// In en, this message translates to:
  /// **'🏆 Wins'**
  String get journalWins;

  /// No description provided for @journalUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished'**
  String get journalUnfinished;

  /// No description provided for @journalNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity recorded on this day.'**
  String get journalNoActivity;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get statsTitle;

  /// No description provided for @statsWeeklyReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get statsWeeklyReview;

  /// No description provided for @statsDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get statsDayStreak;

  /// No description provided for @statsBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statsBestStreak;

  /// No description provided for @statsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statsCompleted;

  /// No description provided for @statsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statsThisWeek;

  /// No description provided for @statsByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get statsByCategory;

  /// No description provided for @statsNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet.'**
  String get statsNoTasks;

  /// No description provided for @weeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week in review'**
  String get weeklyTitle;

  /// No description provided for @weeklyLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get weeklyLastWeek;

  /// No description provided for @weeklyCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate ({done} / {total} tasks)'**
  String weeklyCompletionRate(int done, int total);

  /// No description provided for @weeklyComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up next week'**
  String get weeklyComingUp;

  /// No description provided for @taskNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get taskNotes;

  /// No description provided for @taskNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet.'**
  String get taskNoNotes;

  /// No description provided for @taskSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get taskSubtasks;

  /// No description provided for @taskBreakItDown.
  ///
  /// In en, this message translates to:
  /// **'Break it down'**
  String get taskBreakItDown;

  /// No description provided for @taskThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get taskThinking;

  /// No description provided for @taskFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get taskFocus;

  /// No description provided for @taskMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get taskMarkDone;

  /// No description provided for @taskNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get taskNotDone;

  /// No description provided for @taskDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get taskDelete;

  /// No description provided for @taskDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently removed.'**
  String taskDeleteConfirm(String title);

  /// No description provided for @taskNoTimeSet.
  ///
  /// In en, this message translates to:
  /// **'No time set'**
  String get taskNoTimeSet;

  /// No description provided for @taskSubtaskProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} sub-tasks'**
  String taskSubtaskProgress(int done, int total);

  /// No description provided for @taskBreakdownFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate subtasks. Try again!'**
  String get taskBreakdownFailed;

  /// No description provided for @zenFocusingOn.
  ///
  /// In en, this message translates to:
  /// **'FOCUSING ON'**
  String get zenFocusingOn;

  /// No description provided for @zenTaskNotFound.
  ///
  /// In en, this message translates to:
  /// **'Task not found'**
  String get zenTaskNotFound;

  /// No description provided for @taskEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskEditTitle;

  /// No description provided for @taskNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get taskNewTitle;

  /// No description provided for @taskTitleField.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskTitleField;

  /// No description provided for @taskNotesField.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get taskNotesField;

  /// No description provided for @taskCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get taskCategory;

  /// No description provided for @taskPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get taskPriority;

  /// No description provided for @taskAddToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get taskAddToCalendar;

  /// No description provided for @taskCalendarFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add that to your calendar.'**
  String get taskCalendarFailed;

  /// No description provided for @taskRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get taskRepeat;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get repeatNone;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @taskRepeatsForever.
  ///
  /// In en, this message translates to:
  /// **'Repeats forever'**
  String get taskRepeatsForever;

  /// No description provided for @taskEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String taskEndsOn(String date);

  /// No description provided for @taskRemoveEndDate.
  ///
  /// In en, this message translates to:
  /// **'Remove end date'**
  String get taskRemoveEndDate;

  /// No description provided for @taskEstimatedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Estimated minutes (optional)'**
  String get taskEstimatedMinutes;

  /// No description provided for @taskSubtasksField.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks'**
  String get taskSubtasksField;

  /// No description provided for @taskAddSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add sub-task'**
  String get taskAddSubtask;

  /// No description provided for @taskSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get taskSaveChanges;

  /// No description provided for @taskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAdd;

  /// No description provided for @widgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Widget preferences saved!'**
  String get widgetSaved;

  /// No description provided for @widgetPreview.
  ///
  /// In en, this message translates to:
  /// **'Task list preview'**
  String get widgetPreview;

  /// No description provided for @widgetSampleOne.
  ///
  /// In en, this message translates to:
  /// **'Buy groceries'**
  String get widgetSampleOne;

  /// No description provided for @widgetSampleTwo.
  ///
  /// In en, this message translates to:
  /// **'Call mom'**
  String get widgetSampleTwo;

  /// No description provided for @widgetBackgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background colour'**
  String get widgetBackgroundColor;

  /// No description provided for @widgetTextColor.
  ///
  /// In en, this message translates to:
  /// **'Text colour'**
  String get widgetTextColor;

  /// No description provided for @widgetOpacity.
  ///
  /// In en, this message translates to:
  /// **'Background opacity: {percent}%'**
  String widgetOpacity(int percent);

  /// No description provided for @widgetCornerRadius.
  ///
  /// In en, this message translates to:
  /// **'Corner radius: {value}'**
  String widgetCornerRadius(int value);

  /// No description provided for @widgetTasksToShow.
  ///
  /// In en, this message translates to:
  /// **'Tasks to show'**
  String get widgetTasksToShow;

  /// No description provided for @widgetTodayOnly.
  ///
  /// In en, this message translates to:
  /// **'Today only'**
  String get widgetTodayOnly;

  /// No description provided for @widgetAllPending.
  ///
  /// In en, this message translates to:
  /// **'All pending'**
  String get widgetAllPending;

  /// No description provided for @widgetSaveApply.
  ///
  /// In en, this message translates to:
  /// **'Save & apply to widget'**
  String get widgetSaveApply;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get authFailed;

  /// No description provided for @gateSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use AI planning.'**
  String get gateSignIn;

  /// No description provided for @gateQuotaSpent.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s AI planning time.'**
  String get gateQuotaSpent;

  /// No description provided for @reviewNothingToAdd.
  ///
  /// In en, this message translates to:
  /// **'No tasks to add.'**
  String get reviewNothingToAdd;

  /// No description provided for @briefingBody.
  ///
  /// In en, this message translates to:
  /// **'Open RiseList and plan your day with your voice. You\'ve got this!'**
  String get briefingBody;

  /// No description provided for @settingsDeleteSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Your data was deleted. Please sign in once more to finish removing your account.'**
  String get settingsDeleteSignInAgain;

  /// No description provided for @settingsDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account: {reason}'**
  String settingsDeleteFailed(String reason);

  /// No description provided for @settingsRoutineName.
  ///
  /// In en, this message translates to:
  /// **'Routine name (e.g. Morning)'**
  String get settingsRoutineName;

  /// No description provided for @settingsRoutineTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks (comma separated)'**
  String get settingsRoutineTasks;

  /// No description provided for @taskDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskDone;

  /// No description provided for @motivation1.
  ///
  /// In en, this message translates to:
  /// **'Let\'s make today count.'**
  String get motivation1;

  /// No description provided for @motivation2.
  ///
  /// In en, this message translates to:
  /// **'One task at a time — you\'ve got this.'**
  String get motivation2;

  /// No description provided for @motivation3.
  ///
  /// In en, this message translates to:
  /// **'Small steps, big wins.'**
  String get motivation3;

  /// No description provided for @motivation4.
  ///
  /// In en, this message translates to:
  /// **'Future you will thank present you.'**
  String get motivation4;

  /// No description provided for @motivation5.
  ///
  /// In en, this message translates to:
  /// **'Progress over perfection.'**
  String get motivation5;

  /// No description provided for @motivation6.
  ///
  /// In en, this message translates to:
  /// **'You\'re more capable than you think.'**
  String get motivation6;

  /// No description provided for @motivation7.
  ///
  /// In en, this message translates to:
  /// **'Focus on what matters first.'**
  String get motivation7;

  /// No description provided for @motivation8.
  ///
  /// In en, this message translates to:
  /// **'Crush the day, one task at a time.'**
  String get motivation8;

  /// No description provided for @complete1.
  ///
  /// In en, this message translates to:
  /// **'Nice work! 🎉'**
  String get complete1;

  /// No description provided for @complete2.
  ///
  /// In en, this message translates to:
  /// **'Another one down! 💪'**
  String get complete2;

  /// No description provided for @complete3.
  ///
  /// In en, this message translates to:
  /// **'You\'re on fire! 🔥'**
  String get complete3;

  /// No description provided for @complete4.
  ///
  /// In en, this message translates to:
  /// **'Keep that momentum going!'**
  String get complete4;

  /// No description provided for @complete5.
  ///
  /// In en, this message translates to:
  /// **'Look at you go! ⭐'**
  String get complete5;

  /// No description provided for @complete6.
  ///
  /// In en, this message translates to:
  /// **'That\'s the spirit!'**
  String get complete6;

  /// No description provided for @complete7.
  ///
  /// In en, this message translates to:
  /// **'Crushed it!'**
  String get complete7;

  /// No description provided for @complete8.
  ///
  /// In en, this message translates to:
  /// **'Productivity unlocked. 🚀'**
  String get complete8;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dayTomorrow;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String durationMinutes(int count);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String durationHours(int count);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutes(int hours, int minutes);

  /// Between a day label and a time; Arabic uses U+060C.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get dateTimeSeparator;

  /// No description provided for @categoryUniversity.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get categoryUniversity;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// No description provided for @categoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// No description provided for @widgetMyTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get widgetMyTasks;

  /// No description provided for @widgetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet.\nTap to speak your day.'**
  String get widgetEmpty;

  /// No description provided for @widgetTapToPlan.
  ///
  /// In en, this message translates to:
  /// **'Tap to plan your day'**
  String get widgetTapToPlan;

  /// No description provided for @widgetCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture your thoughts'**
  String get widgetCaptureTitle;

  /// No description provided for @widgetTapToBegin.
  ///
  /// In en, this message translates to:
  /// **'Tap to begin'**
  String get widgetTapToBegin;

  /// No description provided for @settingsSpokenSummary.
  ///
  /// In en, this message translates to:
  /// **'Speak a summary'**
  String get settingsSpokenSummary;

  /// No description provided for @settingsSpokenSummarySub.
  ///
  /// In en, this message translates to:
  /// **'Read the plan aloud when it\'s ready'**
  String get settingsSpokenSummarySub;

  /// No description provided for @settingsAutoStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording instantly'**
  String get settingsAutoStart;

  /// No description provided for @settingsAutoStartSub.
  ///
  /// In en, this message translates to:
  /// **'Tile, widget, briefing and Assistant open straight into recording'**
  String get settingsAutoStartSub;

  /// No description provided for @notifGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'☀️ Good morning!'**
  String get notifGoodMorning;

  /// No description provided for @notifWeeklyReview.
  ///
  /// In en, this message translates to:
  /// **'🗓️ Weekly review'**
  String get notifWeeklyReview;

  /// No description provided for @briefingBodyWithTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task planned today — tap to plan the rest.} other{{count} tasks planned today — tap to plan the rest.}}'**
  String briefingBodyWithTasks(int count);

  /// No description provided for @notifWeeklyReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to see your progress and what\'s coming up.'**
  String get notifWeeklyReviewBody;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return LAr();
    case 'en':
      return LEn();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
