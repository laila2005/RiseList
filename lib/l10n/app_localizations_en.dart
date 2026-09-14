// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Speak your day. We organize it.';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionGotIt => 'Got it';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get navHome => 'Home';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get splashWakeUp => 'Wake up';

  @override
  String get splashSpeakYourDay => 'Speak your day';

  @override
  String get splashGetItDone => 'Get it done';

  @override
  String get splashTagline => 'Rise. Speak. Done.';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authName => 'Your name';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authNoAccount => 'New here? Create an account';

  @override
  String get authTryAsGuest => 'Try as guest';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authResetBody =>
      'Enter your email address to receive a password reset link.';

  @override
  String get authResetSend => 'Send';

  @override
  String get authResetSent => 'Password reset link sent! Check your email.';

  @override
  String get authErrorName => 'Please enter your name.';

  @override
  String get authErrorEmail => 'Please enter a valid email address.';

  @override
  String get authErrorPassword => 'Password must be at least 6 characters.';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String homeGreeting(String greeting, String name) {
    return '$greeting, $name!';
  }

  @override
  String get homeProgressDone => 'done';

  @override
  String get homeBlankCanvas => 'Your day is a blank canvas.';

  @override
  String get homeAllDone => 'All done — amazing work today! 🎉';

  @override
  String homeTasksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks left to conquer.',
      one: '1 task left to conquer.',
    );
    return '$_temp0';
  }

  @override
  String get homeQuickAddHint => 'Or type your task here...';

  @override
  String get homeEmptyTitle => 'No tasks for today yet';

  @override
  String get homeEmptyBody =>
      'Tap the mic and tell me what you need to do today — I\'ll turn it into a plan.';

  @override
  String get homeSectionTodo => 'To do';

  @override
  String get homeSectionCompleted => 'Completed';

  @override
  String get homeSectionCarriedOver => 'Carried over';

  @override
  String get homeMoveToToday => 'Move to today';

  @override
  String homeStreakYesterday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You conquered $count tasks yesterday.',
      one: 'You conquered 1 task yesterday.',
    );
    return '$_temp0';
  }

  @override
  String get homeStreakDontBreak => 'Don\'t break the streak!';

  @override
  String get voiceTitle => 'Speak your day';

  @override
  String get voiceReady => 'Ready when you are';

  @override
  String get voiceReadyBody =>
      'Just speak naturally — English, Arabic, or a mix. It figures out the language automatically.';

  @override
  String get voiceLanguagePill => '🌐 English · العربية · a mix';

  @override
  String get voiceTapToFinish => 'Tap to finish';

  @override
  String get voiceTapToStart => 'Tap to start';

  @override
  String get voiceListening => 'Listening… speak in English, Arabic, or both.';

  @override
  String get voiceProcessingTitle => 'Turning your words into a plan…';

  @override
  String get voiceProcessingBody =>
      'Transcribing, sorting, scheduling and prioritizing.';

  @override
  String get voiceScopeToday => 'Today';

  @override
  String get voiceScopeWeek => 'This week';

  @override
  String voiceQueuedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved offline — tap to plan',
      one: '1 saved offline — tap to plan',
    );
    return '$_temp0';
  }

  @override
  String get voiceErrorMic =>
      'Microphone permission is required to capture your tasks.';

  @override
  String get voiceSavedOffline =>
      'No connection — saved. I\'ll plan it when you\'re back online.';

  @override
  String get voiceStillOffline =>
      'Still can\'t connect — kept your recording saved.';

  @override
  String get errorDailyLimit =>
      'RiseList\'s AI has hit its daily limit for everyone.\n\nIt resets at midnight — nothing is wrong with your recording.';

  @override
  String get errorBurst =>
      'That was quick! Give it a few seconds and try again.';

  @override
  String get errorTruncated =>
      'That was a lot in one go.\n\nTry splitting it into two shorter recordings.';

  @override
  String get errorTooLong =>
      'That recording is too long.\n\nTry keeping it to a few minutes at a time.';

  @override
  String get errorSignIn => 'Please sign in again to use AI planning.';

  @override
  String get errorBusy =>
      'The AI service is busy right now.\n\nTry again in a moment.';

  @override
  String get errorUnavailable => 'AI planning is unavailable in this build.';

  @override
  String get errorGeneric =>
      'Couldn\'t process your tasks.\n\nCheck your connection and try again.';

  @override
  String get reviewTitle => 'Confirm your day';

  @override
  String reviewFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I found $count tasks. Tweak anything, then confirm.',
      one: 'I found 1 task. Tweak anything, then confirm.',
    );
    return '$_temp0';
  }

  @override
  String reviewAddTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count tasks',
      one: 'Add 1 task',
    );
    return '$_temp0';
  }

  @override
  String get reviewSaving => 'Saving…';

  @override
  String get reviewSetTime => 'Set time';

  @override
  String reviewAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks added to your day 🎯',
      one: '1 task added to your day 🎯',
    );
    return '$_temp0';
  }

  @override
  String reviewSpoken(int count) {
    return 'Got it! I\'ve organized $count tasks for you.';
  }

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGuestAccount => 'Guest account';

  @override
  String settingsStreakPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsSectionReminders => 'Reminders & motivation';

  @override
  String get settingsTaskReminders => 'Task reminders';

  @override
  String get settingsTaskRemindersBody => 'Get nudged before each task';

  @override
  String get settingsRemindBefore => 'Remind me before';

  @override
  String settingsMinutes(int count) {
    return '$count min';
  }

  @override
  String get settingsMorningBriefing => 'Morning briefing';

  @override
  String settingsMorningBriefingBody(String time) {
    return 'Daily at $time';
  }

  @override
  String get settingsBriefingTime => 'Briefing time';

  @override
  String get settingsEncouraging => 'Encouraging messages';

  @override
  String get settingsSectionCategories => 'Categories';

  @override
  String get settingsAddCategory => 'Add category';

  @override
  String get settingsNewCategory => 'New category';

  @override
  String get settingsCategoryHint => 'e.g. Fitness';

  @override
  String get settingsSectionRoutines => 'Smart routines';

  @override
  String get settingsRoutinesHelp =>
      'Say \"start [routine name]\" to auto-create these tasks.';

  @override
  String get settingsAddRoutine => 'Add routine';

  @override
  String get settingsSectionAi => 'AI & extras';

  @override
  String get settingsWidgetCustomization => 'Widget customization';

  @override
  String get settingsWidgetCustomizationBody =>
      'Change colors, styles, and data scope';

  @override
  String get settingsVoicePlanning => 'Voice planning';

  @override
  String get settingsVoicePlanningToday => 'Voice planning today';

  @override
  String get settingsAllowanceChecking => 'Checking your allowance…';

  @override
  String get settingsAllowanceError => 'Couldn\'t load your allowance.';

  @override
  String get settingsAllowanceUnlimited => 'Unlimited with Pro';

  @override
  String settingsAllowanceUsed(int used, int total) {
    return '$used / $total min';
  }

  @override
  String get settingsAllowanceResets => 'Resets at midnight.';

  @override
  String settingsAllowanceLeft(int count) {
    return '$count min left — resets at midnight.';
  }

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteTitle => 'Delete account?';

  @override
  String get settingsDeleteBody =>
      'This permanently deletes your account and ALL your tasks, categories and settings. This cannot be undone.';

  @override
  String get settingsDeleteConfirm => 'Delete everything';

  @override
  String get paywallTitle => 'You\'ve used today\'s planning time';

  @override
  String paywallBody(int minutes) {
    return 'Free includes $minutes minutes of voice planning a day, and it resets at midnight.';
  }

  @override
  String get paywallProTitle => 'RiseList Pro';

  @override
  String paywallProBody(int minutes) {
    return '$minutes minutes of voice planning a day — about an hour of talking. Plus priority support. Cancel anytime.';
  }

  @override
  String get paywallGoPro => 'Go Pro';

  @override
  String get paywallSoonTitle => 'Pro is launching soon';

  @override
  String get paywallSoonBody =>
      'Subscriptions aren\'t live yet. Your free planning time resets at midnight — see you tomorrow morning.';

  @override
  String get paywallWhyLimit =>
      'Why is there a limit? Every voice plan costs real money to run. The daily allowance keeps RiseList free for everyone.';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarAiReschedule => 'AI reschedule';

  @override
  String get calendarRescheduled => 'Tasks rescheduled successfully!';

  @override
  String get calendarNothingScheduled => 'Nothing scheduled';

  @override
  String get calendarNothingScheduledBody => 'No tasks planned for this day.';

  @override
  String get journalRestDay => 'Rest day';

  @override
  String get journalSolidEffort => 'Solid effort';

  @override
  String get journalGreatProgress => 'Great progress';

  @override
  String get journalLegendaryDay => 'Legendary day';

  @override
  String journalTasksWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks won',
      one: '1 task won',
    );
    return '$_temp0';
  }

  @override
  String get journalWins => '🏆 Wins';

  @override
  String get journalUnfinished => 'Unfinished';

  @override
  String get journalNoActivity => 'No activity recorded on this day.';

  @override
  String get statsTitle => 'Your progress';

  @override
  String get statsWeeklyReview => 'Weekly review';

  @override
  String get statsDayStreak => 'Day streak';

  @override
  String get statsBestStreak => 'Best streak';

  @override
  String get statsCompleted => 'Completed';

  @override
  String get statsThisWeek => 'This week';

  @override
  String get statsByCategory => 'By category';

  @override
  String get statsNoTasks => 'No tasks yet.';

  @override
  String get weeklyTitle => 'Your week in review';

  @override
  String get weeklyLastWeek => 'Last week';

  @override
  String weeklyCompletionRate(int done, int total) {
    return 'Completion rate ($done / $total tasks)';
  }

  @override
  String get weeklyComingUp => 'Coming up next week';

  @override
  String get taskNotes => 'Notes';

  @override
  String get taskNoNotes => 'No notes yet.';

  @override
  String get taskSubtasks => 'Subtasks';

  @override
  String get taskBreakItDown => 'Break it down';

  @override
  String get taskThinking => 'Thinking...';

  @override
  String get taskFocus => 'Focus';

  @override
  String get taskMarkDone => 'Mark done';

  @override
  String get taskNotDone => 'Not done';

  @override
  String get taskDelete => 'Delete task';

  @override
  String taskDeleteConfirm(String title) {
    return '\"$title\" will be permanently removed.';
  }

  @override
  String get taskNoTimeSet => 'No time set';

  @override
  String taskSubtaskProgress(int done, int total) {
    return '$done/$total sub-tasks';
  }

  @override
  String get taskBreakdownFailed => 'Could not generate subtasks. Try again!';

  @override
  String get zenFocusingOn => 'FOCUSING ON';

  @override
  String get zenTaskNotFound => 'Task not found';

  @override
  String get taskEditTitle => 'Edit task';

  @override
  String get taskNewTitle => 'New task';

  @override
  String get taskTitleField => 'Task title';

  @override
  String get taskNotesField => 'Notes (optional)';

  @override
  String get taskCategory => 'Category';

  @override
  String get taskPriority => 'Priority';

  @override
  String get taskAddToCalendar => 'Add to calendar';

  @override
  String get taskCalendarFailed => 'Couldn\'t add that to your calendar.';

  @override
  String get taskRepeat => 'Repeat';

  @override
  String get repeatNone => 'None';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get taskRepeatsForever => 'Repeats forever';

  @override
  String taskEndsOn(String date) {
    return 'Ends $date';
  }

  @override
  String get taskRemoveEndDate => 'Remove end date';

  @override
  String get taskEstimatedMinutes => 'Estimated minutes (optional)';

  @override
  String get taskSubtasksField => 'Sub-tasks';

  @override
  String get taskAddSubtask => 'Add sub-task';

  @override
  String get taskSaveChanges => 'Save changes';

  @override
  String get taskAdd => 'Add task';

  @override
  String get widgetSaved => 'Widget preferences saved!';

  @override
  String get widgetPreview => 'Task list preview';

  @override
  String get widgetSampleOne => 'Buy groceries';

  @override
  String get widgetSampleTwo => 'Call mom';

  @override
  String get widgetBackgroundColor => 'Background colour';

  @override
  String get widgetTextColor => 'Text colour';

  @override
  String widgetOpacity(int percent) {
    return 'Background opacity: $percent%';
  }

  @override
  String widgetCornerRadius(int value) {
    return 'Corner radius: $value';
  }

  @override
  String get widgetTasksToShow => 'Tasks to show';

  @override
  String get widgetTodayOnly => 'Today only';

  @override
  String get widgetAllPending => 'All pending';

  @override
  String get widgetSaveApply => 'Save & apply to widget';

  @override
  String get authFailed => 'Authentication failed';

  @override
  String get gateSignIn => 'Sign in to use AI planning.';

  @override
  String get gateQuotaSpent => 'You\'ve used today\'s AI planning time.';

  @override
  String get reviewNothingToAdd => 'No tasks to add.';

  @override
  String get briefingBody =>
      'Open RiseList and plan your day with your voice. You\'ve got this!';

  @override
  String get settingsDeleteSignInAgain =>
      'Your data was deleted. Please sign in once more to finish removing your account.';

  @override
  String settingsDeleteFailed(String reason) {
    return 'Could not delete account: $reason';
  }

  @override
  String get settingsRoutineName => 'Routine name (e.g. Morning)';

  @override
  String get settingsRoutineTasks => 'Tasks (comma separated)';

  @override
  String get taskDone => 'Done';

  @override
  String get motivation1 => 'Let\'s make today count.';

  @override
  String get motivation2 => 'One task at a time — you\'ve got this.';

  @override
  String get motivation3 => 'Small steps, big wins.';

  @override
  String get motivation4 => 'Future you will thank present you.';

  @override
  String get motivation5 => 'Progress over perfection.';

  @override
  String get motivation6 => 'You\'re more capable than you think.';

  @override
  String get motivation7 => 'Focus on what matters first.';

  @override
  String get motivation8 => 'Crush the day, one task at a time.';

  @override
  String get complete1 => 'Nice work! 🎉';

  @override
  String get complete2 => 'Another one down! 💪';

  @override
  String get complete3 => 'You\'re on fire! 🔥';

  @override
  String get complete4 => 'Keep that momentum going!';

  @override
  String get complete5 => 'Look at you go! ⭐';

  @override
  String get complete6 => 'That\'s the spirit!';

  @override
  String get complete7 => 'Crushed it!';

  @override
  String get complete8 => 'Productivity unlocked. 🚀';

  @override
  String get dayToday => 'Today';

  @override
  String get dayTomorrow => 'Tomorrow';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String durationMinutes(int count) {
    return '${count}m';
  }

  @override
  String durationHours(int count) {
    return '${count}h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get dateTimeSeparator => ', ';

  @override
  String get categoryUniversity => 'University';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get widgetMyTasks => 'My Tasks';

  @override
  String get widgetEmpty => 'Nothing planned yet.\nTap to speak your day.';

  @override
  String get widgetTapToPlan => 'Tap to plan your day';

  @override
  String get widgetCaptureTitle => 'Capture your thoughts';

  @override
  String get widgetTapToBegin => 'Tap to begin';

  @override
  String get settingsSpokenSummary => 'Speak a summary';

  @override
  String get settingsSpokenSummarySub => 'Read the plan aloud when it\'s ready';

  @override
  String get settingsAutoStart => 'Start recording instantly';

  @override
  String get settingsAutoStartSub =>
      'Tile, widget, briefing and Assistant open straight into recording';

  @override
  String get notifGoodMorning => '☀️ Good morning!';

  @override
  String get notifWeeklyReview => '🗓️ Weekly review';

  @override
  String briefingBodyWithTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks planned today — tap to plan the rest.',
      one: '1 task planned today — tap to plan the rest.',
    );
    return '$_temp0';
  }

  @override
  String get notifWeeklyReviewBody =>
      'Tap to see your progress and what\'s coming up.';
}
