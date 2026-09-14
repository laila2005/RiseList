// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class LAr extends L {
  LAr([String locale = 'ar']) : super(locale);

  @override
  String get appTagline => 'تحدّث عن يومك، ونحن ننظّمه.';

  @override
  String get actionAdd => 'إضافة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionEdit => 'تعديل';

  @override
  String get actionGotIt => 'تمام';

  @override
  String get actionTryAgain => 'حاول مرة أخرى';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get navStats => 'الإحصائيات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get splashWakeUp => 'استيقظ';

  @override
  String get splashSpeakYourDay => 'تحدّث عن يومك';

  @override
  String get splashGetItDone => 'أنجِز';

  @override
  String get splashTagline => 'استيقظ. تحدّث. أنجز.';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authName => 'اسمك';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get authNoAccount => 'جديد هنا؟ أنشئ حسابًا';

  @override
  String get authTryAsGuest => 'جرّب كضيف';

  @override
  String get authResetTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetBody =>
      'أدخل بريدك الإلكتروني لتصلك رسالة إعادة تعيين كلمة المرور.';

  @override
  String get authResetSend => 'إرسال';

  @override
  String get authResetSent => 'تم إرسال رابط إعادة التعيين! تفقّد بريدك.';

  @override
  String get authErrorName => 'من فضلك أدخل اسمك.';

  @override
  String get authErrorEmail => 'من فضلك أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get authErrorPassword => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'مساء الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String homeGreeting(String greeting, String name) {
    return '$greeting يا $name!';
  }

  @override
  String get homeProgressDone => 'مكتملة';

  @override
  String get homeBlankCanvas => 'يومك صفحة بيضاء.';

  @override
  String get homeAllDone => 'خلصت كل حاجة — شغل رائع النهارده! 🎉';

  @override
  String homeTasksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count مهمة.',
      many: 'بقيت $count مهمة.',
      few: 'بقيت $count مهام.',
      two: 'بقيت مهمتان.',
      one: 'بقيت مهمة واحدة.',
      zero: 'لا مهام متبقية.',
    );
    return '$_temp0';
  }

  @override
  String get homeQuickAddHint => 'أو اكتب مهمتك هنا...';

  @override
  String get homeEmptyTitle => 'لا توجد مهام اليوم بعد';

  @override
  String get homeEmptyBody =>
      'اضغط على الميكروفون وقل لي ما تريد إنجازه اليوم — وسأحوّله إلى خطة.';

  @override
  String get homeSectionTodo => 'للتنفيذ';

  @override
  String get homeSectionCompleted => 'المكتملة';

  @override
  String get homeSectionCarriedOver => 'مُرحّلة من قبل';

  @override
  String get homeMoveToToday => 'انقلها إلى اليوم';

  @override
  String homeStreakYesterday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أنجزت $count مهمة أمس.',
      many: 'أنجزت $count مهمة أمس.',
      few: 'أنجزت $count مهام أمس.',
      two: 'أنجزت مهمتين أمس.',
      one: 'أنجزت مهمة واحدة أمس.',
      zero: 'لم تنجز مهامًا أمس.',
    );
    return '$_temp0';
  }

  @override
  String get homeStreakDontBreak => 'لا تكسر السلسلة!';

  @override
  String get voiceTitle => 'تحدّث عن يومك';

  @override
  String get voiceReady => 'جاهز عندما تكون مستعدًا';

  @override
  String get voiceReadyBody =>
      'تحدّث بطبيعتك — بالعربية أو الإنجليزية أو خليط من الاثنين. سيتعرّف على اللغة تلقائيًا.';

  @override
  String get voiceLanguagePill => '🌐 العربية · English · خليط';

  @override
  String get voiceTapToFinish => 'اضغط للإنهاء';

  @override
  String get voiceTapToStart => 'اضغط للبدء';

  @override
  String get voiceListening =>
      'أستمع إليك… تحدّث بالعربية أو الإنجليزية أو الاثنين.';

  @override
  String get voiceProcessingTitle => 'أحوّل كلامك إلى خطة…';

  @override
  String get voiceProcessingBody =>
      'أفرّغ الكلام، وأرتّب، وأجدول، وأحدّد الأولويات.';

  @override
  String get voiceScopeToday => 'اليوم';

  @override
  String get voiceScopeWeek => 'هذا الأسبوع';

  @override
  String voiceQueuedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل محفوظ — اضغط للتخطيط',
      many: '$count تسجيلًا محفوظًا — اضغط للتخطيط',
      few: '$count تسجيلات محفوظة — اضغط للتخطيط',
      two: 'تسجيلان محفوظان — اضغط للتخطيط',
      one: 'تسجيل واحد محفوظ — اضغط للتخطيط',
      zero: 'لا تسجيلات محفوظة',
    );
    return '$_temp0';
  }

  @override
  String get voiceErrorMic => 'نحتاج إذن الميكروفون لتسجيل مهامك.';

  @override
  String get voiceSavedOffline =>
      'لا يوجد اتصال — حفظت التسجيل. سأخطّطه فور عودة الإنترنت.';

  @override
  String get voiceStillOffline => 'ما زال الاتصال منقطعًا — احتفظت بتسجيلك.';

  @override
  String get errorDailyLimit =>
      'وصل الذكاء الاصطناعي في RiseList إلى حدّه اليومي لجميع المستخدمين.\n\nسيُعاد ضبطه منتصف الليل — لا مشكلة في تسجيلك.';

  @override
  String get errorBurst => 'بسرعة! انتظر بضع ثوانٍ ثم حاول مرة أخرى.';

  @override
  String get errorTruncated =>
      'كان هذا كثيرًا دفعة واحدة.\n\nجرّب تقسيمه إلى تسجيلين أقصر.';

  @override
  String get errorTooLong =>
      'التسجيل طويل جدًا.\n\nحاول أن تبقيه في حدود بضع دقائق.';

  @override
  String get errorSignIn =>
      'من فضلك سجّل الدخول مرة أخرى لاستخدام التخطيط الذكي.';

  @override
  String get errorBusy => 'الخدمة مشغولة حاليًا.\n\nحاول مرة أخرى بعد لحظات.';

  @override
  String get errorUnavailable => 'التخطيط الذكي غير متاح في هذه النسخة.';

  @override
  String get errorGeneric =>
      'تعذّر تجهيز مهامك.\n\nتأكد من اتصالك وحاول مرة أخرى.';

  @override
  String get reviewTitle => 'أكّد يومك';

  @override
  String reviewFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وجدت $count مهمة. عدّل ما تشاء ثم أكّد.',
      many: 'وجدت $count مهمة. عدّل ما تشاء ثم أكّد.',
      few: 'وجدت $count مهام. عدّل ما تشاء ثم أكّد.',
      two: 'وجدت مهمتين. عدّل ما تشاء ثم أكّد.',
      one: 'وجدت مهمة واحدة. عدّل ما تشاء ثم أكّد.',
      zero: 'لم أجد مهامًا.',
    );
    return '$_temp0';
  }

  @override
  String reviewAddTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضف $count مهمة',
      many: 'أضف $count مهمة',
      few: 'أضف $count مهام',
      two: 'أضف مهمتين',
      one: 'أضف مهمة واحدة',
      zero: 'لا مهام لإضافتها',
    );
    return '$_temp0';
  }

  @override
  String get reviewSaving => 'جارٍ الحفظ…';

  @override
  String get reviewSetTime => 'حدّد الوقت';

  @override
  String reviewAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيفت $count مهمة إلى يومك 🎯',
      many: 'أُضيفت $count مهمة إلى يومك 🎯',
      few: 'أُضيفت $count مهام إلى يومك 🎯',
      two: 'أُضيفت مهمتان إلى يومك 🎯',
      one: 'أُضيفت مهمة واحدة إلى يومك 🎯',
      zero: 'لم تُضف مهام',
    );
    return '$_temp0';
  }

  @override
  String reviewSpoken(int count) {
    return 'تمام! رتّبت لك $count مهمة.';
  }

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsGuestAccount => 'حساب ضيف';

  @override
  String settingsStreakPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سلسلة $count يوم',
      many: 'سلسلة $count يومًا',
      few: 'سلسلة $count أيام',
      two: 'سلسلة يومين',
      one: 'سلسلة يوم واحد',
      zero: 'لا سلسلة بعد',
    );
    return '$_temp0';
  }

  @override
  String get settingsSectionAppearance => 'المظهر';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get settingsThemeSystem => 'حسب النظام';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageSystem => 'حسب النظام';

  @override
  String get settingsSectionReminders => 'التذكيرات والتحفيز';

  @override
  String get settingsTaskReminders => 'تذكيرات المهام';

  @override
  String get settingsTaskRemindersBody => 'نبّهني قبل كل مهمة';

  @override
  String get settingsRemindBefore => 'ذكّرني قبل';

  @override
  String settingsMinutes(int count) {
    return '$count دقيقة';
  }

  @override
  String get settingsMorningBriefing => 'ملخّص الصباح';

  @override
  String settingsMorningBriefingBody(String time) {
    return 'يوميًا في $time';
  }

  @override
  String get settingsBriefingTime => 'وقت الملخّص';

  @override
  String get settingsEncouraging => 'رسائل تشجيعية';

  @override
  String get settingsSectionCategories => 'التصنيفات';

  @override
  String get settingsAddCategory => 'أضف تصنيفًا';

  @override
  String get settingsNewCategory => 'تصنيف جديد';

  @override
  String get settingsCategoryHint => 'مثال: رياضة';

  @override
  String get settingsSectionRoutines => 'الروتينات الذكية';

  @override
  String get settingsRoutinesHelp =>
      'قل \"ابدأ [اسم الروتين]\" لإنشاء هذه المهام تلقائيًا.';

  @override
  String get settingsAddRoutine => 'أضف روتينًا';

  @override
  String get settingsSectionAi => 'الذكاء الاصطناعي والمزيد';

  @override
  String get settingsWidgetCustomization => 'تخصيص الأداة';

  @override
  String get settingsWidgetCustomizationBody =>
      'غيّر الألوان والأنماط ونطاق البيانات';

  @override
  String get settingsVoicePlanning => 'التخطيط الصوتي';

  @override
  String get settingsVoicePlanningToday => 'التخطيط الصوتي اليوم';

  @override
  String get settingsAllowanceChecking => 'أتحقق من رصيدك…';

  @override
  String get settingsAllowanceError => 'تعذّر تحميل رصيدك.';

  @override
  String get settingsAllowanceUnlimited => 'غير محدود مع Pro';

  @override
  String settingsAllowanceUsed(int used, int total) {
    return '$used / $total دقيقة';
  }

  @override
  String get settingsAllowanceResets => 'يُعاد الضبط منتصف الليل.';

  @override
  String settingsAllowanceLeft(int count) {
    return 'بقيت $count دقيقة — يُعاد الضبط منتصف الليل.';
  }

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteTitle => 'حذف الحساب؟';

  @override
  String get settingsDeleteBody =>
      'سيؤدي هذا إلى حذف حسابك وكل مهامك وتصنيفاتك وإعداداتك نهائيًا. لا يمكن التراجع عن هذا.';

  @override
  String get settingsDeleteConfirm => 'احذف كل شيء';

  @override
  String get paywallTitle => 'استهلكت وقت التخطيط لهذا اليوم';

  @override
  String paywallBody(int minutes) {
    return 'الباقة المجانية تشمل $minutes دقيقة من التخطيط الصوتي يوميًا، ويُعاد ضبطها منتصف الليل.';
  }

  @override
  String get paywallProTitle => 'RiseList Pro';

  @override
  String paywallProBody(int minutes) {
    return '$minutes دقيقة من التخطيط الصوتي يوميًا — أي نحو ساعة من الكلام. بالإضافة إلى دعم ذي أولوية. يمكنك الإلغاء في أي وقت.';
  }

  @override
  String get paywallGoPro => 'اشترك في Pro';

  @override
  String get paywallSoonTitle => 'Pro قادم قريبًا';

  @override
  String get paywallSoonBody =>
      'الاشتراكات لم تُفعّل بعد. سيُعاد ضبط وقتك المجاني منتصف الليل — نراك صباح الغد.';

  @override
  String get paywallWhyLimit =>
      'لماذا يوجد حدّ؟ كل خطة صوتية لها تكلفة فعلية. الرصيد اليومي هو ما يبقي RiseList مجانيًا للجميع.';

  @override
  String get calendarTitle => 'التقويم';

  @override
  String get calendarAiReschedule => 'إعادة جدولة ذكية';

  @override
  String get calendarRescheduled => 'أُعيدت جدولة المهام بنجاح!';

  @override
  String get calendarNothingScheduled => 'لا شيء مجدول';

  @override
  String get calendarNothingScheduledBody => 'لا توجد مهام مخطّطة لهذا اليوم.';

  @override
  String get journalRestDay => 'يوم راحة';

  @override
  String get journalSolidEffort => 'مجهود جيد';

  @override
  String get journalGreatProgress => 'تقدّم رائع';

  @override
  String get journalLegendaryDay => 'يوم أسطوري';

  @override
  String journalTasksWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة أُنجزت',
      many: '$count مهمة أُنجزت',
      few: '$count مهام أُنجزت',
      two: 'مهمتان أُنجزتا',
      one: 'مهمة واحدة أُنجزت',
      zero: 'لا مهام',
    );
    return '$_temp0';
  }

  @override
  String get journalWins => '🏆 الإنجازات';

  @override
  String get journalUnfinished => 'غير مكتملة';

  @override
  String get journalNoActivity => 'لا نشاط مسجّل في هذا اليوم.';

  @override
  String get statsTitle => 'تقدّمك';

  @override
  String get statsWeeklyReview => 'المراجعة الأسبوعية';

  @override
  String get statsDayStreak => 'سلسلة الأيام';

  @override
  String get statsBestStreak => 'أطول سلسلة';

  @override
  String get statsCompleted => 'المكتملة';

  @override
  String get statsThisWeek => 'هذا الأسبوع';

  @override
  String get statsByCategory => 'حسب التصنيف';

  @override
  String get statsNoTasks => 'لا مهام بعد.';

  @override
  String get weeklyTitle => 'أسبوعك في سطور';

  @override
  String get weeklyLastWeek => 'الأسبوع الماضي';

  @override
  String weeklyCompletionRate(int done, int total) {
    return 'نسبة الإنجاز ($done من $total مهمة)';
  }

  @override
  String get weeklyComingUp => 'الأسبوع القادم';

  @override
  String get taskNotes => 'ملاحظات';

  @override
  String get taskNoNotes => 'لا ملاحظات بعد.';

  @override
  String get taskSubtasks => 'المهام الفرعية';

  @override
  String get taskBreakItDown => 'قسّمها';

  @override
  String get taskThinking => 'أفكّر...';

  @override
  String get taskFocus => 'تركيز';

  @override
  String get taskMarkDone => 'تحديد كمكتملة';

  @override
  String get taskNotDone => 'غير مكتملة';

  @override
  String get taskDelete => 'حذف المهمة';

  @override
  String taskDeleteConfirm(String title) {
    return 'سيتم حذف \"$title\" نهائيًا.';
  }

  @override
  String get taskNoTimeSet => 'لم يُحدَّد وقت';

  @override
  String taskSubtaskProgress(int done, int total) {
    return '$done/$total مهام فرعية';
  }

  @override
  String get taskBreakdownFailed =>
      'تعذّر توليد المهام الفرعية. حاول مرة أخرى!';

  @override
  String get zenFocusingOn => 'التركيز على';

  @override
  String get zenTaskNotFound => 'لم يتم العثور على المهمة';

  @override
  String get taskEditTitle => 'تعديل المهمة';

  @override
  String get taskNewTitle => 'مهمة جديدة';

  @override
  String get taskTitleField => 'عنوان المهمة';

  @override
  String get taskNotesField => 'ملاحظات (اختياري)';

  @override
  String get taskCategory => 'التصنيف';

  @override
  String get taskPriority => 'الأولوية';

  @override
  String get taskAddToCalendar => 'أضف إلى التقويم';

  @override
  String get taskCalendarFailed => 'تعذّرت إضافتها إلى تقويمك.';

  @override
  String get taskRepeat => 'التكرار';

  @override
  String get repeatNone => 'بدون';

  @override
  String get repeatDaily => 'يوميًا';

  @override
  String get repeatWeekly => 'أسبوعيًا';

  @override
  String get taskRepeatsForever => 'يتكرر دائمًا';

  @override
  String taskEndsOn(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get taskRemoveEndDate => 'إزالة تاريخ الانتهاء';

  @override
  String get taskEstimatedMinutes => 'المدة المتوقعة بالدقائق (اختياري)';

  @override
  String get taskSubtasksField => 'المهام الفرعية';

  @override
  String get taskAddSubtask => 'أضف مهمة فرعية';

  @override
  String get taskSaveChanges => 'حفظ التعديلات';

  @override
  String get taskAdd => 'أضف المهمة';

  @override
  String get widgetSaved => 'تم حفظ إعدادات الأداة!';

  @override
  String get widgetPreview => 'معاينة قائمة المهام';

  @override
  String get widgetSampleOne => 'شراء البقالة';

  @override
  String get widgetSampleTwo => 'الاتصال بأمي';

  @override
  String get widgetBackgroundColor => 'لون الخلفية';

  @override
  String get widgetTextColor => 'لون النص';

  @override
  String widgetOpacity(int percent) {
    return 'شفافية الخلفية: $percent%';
  }

  @override
  String widgetCornerRadius(int value) {
    return 'استدارة الحواف: $value';
  }

  @override
  String get widgetTasksToShow => 'المهام المعروضة';

  @override
  String get widgetTodayOnly => 'اليوم فقط';

  @override
  String get widgetAllPending => 'كل المهام المعلّقة';

  @override
  String get widgetSaveApply => 'احفظ وطبّق على الأداة';

  @override
  String get authFailed => 'فشل تسجيل الدخول';

  @override
  String get gateSignIn => 'سجّل الدخول لاستخدام التخطيط الذكي.';

  @override
  String get gateQuotaSpent => 'استهلكت وقت التخطيط الذكي لهذا اليوم.';

  @override
  String get reviewNothingToAdd => 'لا توجد مهام لإضافتها.';

  @override
  String get briefingBody =>
      'افتح RiseList وخطّط يومك بصوتك. أنت قادر على ذلك!';

  @override
  String get settingsDeleteSignInAgain =>
      'تم حذف بياناتك. من فضلك سجّل الدخول مرة أخرى لإتمام حذف حسابك.';

  @override
  String settingsDeleteFailed(String reason) {
    return 'تعذّر حذف الحساب: $reason';
  }

  @override
  String get settingsRoutineName => 'اسم الروتين (مثال: الصباح)';

  @override
  String get settingsRoutineTasks => 'المهام (مفصولة بفواصل)';

  @override
  String get taskDone => 'مكتملة';

  @override
  String get motivation1 => 'خلّي النهارده يفرق.';

  @override
  String get motivation2 => 'مهمة واحدة في كل مرة — أنت قادر.';

  @override
  String get motivation3 => 'خطوات صغيرة، إنجازات كبيرة.';

  @override
  String get motivation4 => 'أنت في المستقبل سيشكرك على اليوم.';

  @override
  String get motivation5 => 'التقدّم أهم من الكمال.';

  @override
  String get motivation6 => 'أنت أقدر مما تظن.';

  @override
  String get motivation7 => 'ابدأ بالأهم.';

  @override
  String get motivation8 => 'انتصر على يومك، مهمة بمهمة.';

  @override
  String get complete1 => 'عمل رائع! 🎉';

  @override
  String get complete2 => 'واحدة كمان خلصت! 💪';

  @override
  String get complete3 => 'أنت مشتعل! 🔥';

  @override
  String get complete4 => 'حافظ على هذا الإيقاع!';

  @override
  String get complete5 => 'ما شاء الله عليك! ⭐';

  @override
  String get complete6 => 'هذه هي الروح!';

  @override
  String get complete7 => 'أنجزتها!';

  @override
  String get complete8 => 'تم فتح الإنتاجية. 🚀';

  @override
  String get dayToday => 'اليوم';

  @override
  String get dayTomorrow => 'غدًا';

  @override
  String get dayYesterday => 'أمس';

  @override
  String durationMinutes(int count) {
    return '$count د';
  }

  @override
  String durationHours(int count) {
    return '$count س';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get dateTimeSeparator => '، ';

  @override
  String get categoryUniversity => 'الجامعة';

  @override
  String get categoryWork => 'العمل';

  @override
  String get categoryPersonal => 'شخصي';

  @override
  String get widgetMyTasks => 'مهامي';

  @override
  String get widgetEmpty => 'مفيش خطة لسه.\nاضغط واحكي يومك.';

  @override
  String get widgetTapToPlan => 'اضغط لتخطيط يومك';

  @override
  String get widgetCaptureTitle => 'احكي اللي في دماغك';

  @override
  String get widgetTapToBegin => 'اضغط للبدء';

  @override
  String get settingsSpokenSummary => 'نطق الملخّص';

  @override
  String get settingsSpokenSummarySub => 'اقرأ الخطة بصوت عالٍ لما تكون جاهزة';

  @override
  String get settingsAutoStart => 'ابدأ التسجيل فورًا';

  @override
  String get settingsAutoStartSub =>
      'الويدجت والتذكير والمساعد يفتحوا التسجيل على طول';

  @override
  String get notifGoodMorning => '☀️ صباح الخير!';

  @override
  String get notifWeeklyReview => '🗓️ مراجعة الأسبوع';

  @override
  String briefingBodyWithTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة النهارده — اضغط لتكمّل خطتك.',
      many: '$count مهمة النهارده — اضغط لتكمّل خطتك.',
      few: '$count مهام النهارده — اضغط لتكمّل خطتك.',
      two: 'مهمتان النهارده — اضغط لتكمّل خطتك.',
      one: 'مهمة واحدة النهارده — اضغط لتكمّل خطتك.',
      zero: 'مفيش مهام النهارده — اضغط لتخطيط يومك.',
    );
    return '$_temp0';
  }

  @override
  String get notifWeeklyReviewBody => 'اضغط لتشوف تقدمك واللي جاي.';
}
