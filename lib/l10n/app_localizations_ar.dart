// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get khatmaMode => 'الختمة';

  @override
  String get returnToMushaf => 'العودة للمصحف';

  @override
  String khatmaGap(int count, String n, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتين',
      one: 'صفحة',
    );
    return 'تجاوزت $_temp0 دون احتساب ($pages)';
  }

  @override
  String get khatmaGapRead => 'قرأتها';

  @override
  String khatmaGapReturn(String p) {
    return 'ارجع إلى $p';
  }

  @override
  String get myKhatma => 'ختمتي';

  @override
  String get continueKhatma => 'استكمال';

  @override
  String newPortionDay(int count, String n, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قرأت أمس $n صفحة. ',
      few: 'قرأت أمس $n صفحات. ',
      two: 'قرأت أمس صفحتين. ',
      one: 'قرأت أمس صفحة. ',
      zero: '',
    );
    return 'بدأ ورد يوم جديد. $_temp0ختمتك محفوظة: $done / $total';
  }

  @override
  String khatmaMissed(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاتتك $n صفحة',
      few: 'فاتتك $n صفحات',
      two: 'فاتتك صفحتان',
      one: 'فاتتك صفحة',
    );
    return '$_temp0';
  }

  @override
  String khatmaMissedShort(String n) {
    return 'فائت $n';
  }

  @override
  String khatmaMissedOptional(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فائت $n صفحة',
      few: 'فائت $n صفحات',
      two: 'فائت صفحتان',
      one: 'فائت صفحة',
    );
    return '$_temp0 (اختياري)';
  }

  @override
  String get khatmaMissedSpread =>
      'اقرأه زيادة على ورد اليوم إن شئت، وإلا توزّع على الأيام الباقية.';

  @override
  String get khatmaMissedKept =>
      'اقرأه زيادة على ورد اليوم إن شئت. وردك اليومي لا يتغير.';

  @override
  String newPortionMissed(
    int count,
    String n,
    String target,
    String onTime,
    String done,
    String total,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاتتك $n صفحة',
      few: 'فاتتك $n صفحات',
      two: 'فاتتك صفحتان',
      one: 'فاتتك صفحة',
    );
    String _temp1 = intl.Intl.selectLogic(onTime, {
      'yes': ' وتختم في موعدك',
      'other': '',
    });
    return 'بدأ ورد يوم جديد. $_temp0، ووردك اليوم $target$_temp1. ختمتك محفوظة: $done / $total';
  }

  @override
  String get exitKhatma => 'العودة للمصحف العادي';

  @override
  String get planOptions => 'إعدادات الختمة';

  @override
  String get planCatchUp => 'تعويض الأيام الفائتة';

  @override
  String get planDate => 'وزّع المتبقي على الأيام حتى الموعد المحدد';

  @override
  String get planExtend => 'حافظ على الورد اليومي ومدّد المدة عند الحاجة';

  @override
  String get planSplit => 'تقسيم الورد على الصلوات';

  @override
  String get planWeights =>
      'عدّل الحصص لتوزيع الصفحات تلقائيًا. الصفر يستثني الصلاة.';

  @override
  String get planAlerts => 'ذكّرني بعد كل صلاة بعشر دقائق';

  @override
  String get planCity => 'حدّد المدينة في مواقيت الصلاة أولًا';

  @override
  String get planMap => 'خريطة الختمة';

  @override
  String get planUnread => 'الصفحات المتبقية';

  @override
  String get planHistory => 'سجل الختمات';

  @override
  String get planAverage => 'متوسط الصفحات في يوم قراءة';

  @override
  String get planTime => 'وقت القراءة المسجّل';

  @override
  String get planGeneral => 'إحصائيات القراءة العامة';

  @override
  String get planManual =>
      'ستُحتسب الصفحات السابقة للصفحة المختارة ويُلغى إنجاز ما بعدها في هذه الختمة فقط.';

  @override
  String get planFirstGap => 'أول صفحة لم تُقرأ';

  @override
  String get planMissing => 'خارج نطاق الختمة';

  @override
  String get planComplete => 'مكتمل';

  @override
  String get planPartial => 'قيد القراءة';

  @override
  String get planNew => 'لم يبدأ';

  @override
  String get appName => 'تَدبِير';

  @override
  String get appTagline => 'قراءة وتدبّر القرآن الكريم';

  @override
  String get home => 'الرئيسية';

  @override
  String get quran => 'المصحف';

  @override
  String get notes => 'الملاحظات';

  @override
  String get bookmarks => 'المحفوظات';

  @override
  String get highlights => 'المميزة';

  @override
  String get search => 'البحث';

  @override
  String get settings => 'الإعدادات';

  @override
  String get salawatReminder => 'تذكير الصلاة على النبي وعلى آله';

  @override
  String get readyReminders => 'تنبيهات جاهزة';

  @override
  String get customReminders => 'تنبيهات مخصّصة';

  @override
  String get portionReminderPreset => 'ورد الختمة';

  @override
  String get portionReminderRequiresPlan => 'ابدأ ختمة لتفعيل هذا التنبيه';

  @override
  String get configureRepeat => 'ضبط التكرار';

  @override
  String get notificationReminders => 'الإشعارات';

  @override
  String get intervalRepeat => 'تكرار';

  @override
  String get salawatReadAloud => 'قراءة الصيغة بصوت';

  @override
  String get salawatNotificationTone => 'نغمة الإشعارات';

  @override
  String get customReminderInterval => 'مدة مخصصة بالدقائق';

  @override
  String get invalidReminderInterval => 'أدخل عدد دقائق أكبر من صفر.';

  @override
  String get salawatIntervalLabel => 'الفاصل بين التذكيرات';

  @override
  String salawatInterval(String minutes) {
    return 'كل $minutes دقيقة';
  }

  @override
  String get salawatToday => 'اليوم';

  @override
  String get salawatTomorrow => 'غدًا';

  @override
  String get notificationRemindersDescription =>
      'اضبط إشعارًا لمرة واحدة أو بالتكرار.';

  @override
  String get alarmPresetsDescription =>
      'شغّل منبّهًا جاهزًا وعدّل وقته، أو أضف منبّهًا بموعد تختاره.';

  @override
  String get reminderCenterCardHint => 'منبّهات وإشعارات';

  @override
  String get reminderCenterTitle => 'التنبيهات';

  @override
  String get addNotificationReminder => 'إضافة تذكير';

  @override
  String get editNotificationReminder => 'تعديل التذكير';

  @override
  String get overlappingReminderTitle => 'منبّه وإشعار في الموعد نفسه';

  @override
  String get overlappingReminderBody =>
      'يوجد إشعار مفعّل لهذا الخيار في الموعد نفسه. هل تريد تشغيل المنبّه وحده أم استقبال الاثنين؟';

  @override
  String get useAlarmOnly => 'تشغيل المنبّه وحده';

  @override
  String get keepBothReminders => 'إبقاء الاثنين';

  @override
  String get savedAlarms => 'المنبّهات المحفوظة';

  @override
  String get savedNotifications => 'الإشعارات المحفوظة';

  @override
  String get salawatPreview => 'استمع للتسجيل';

  @override
  String get salawatPreviewStop => 'إيقاف الاستماع';

  @override
  String get salawatPreviewFailed => 'تعذّر تشغيل التسجيل';

  @override
  String get salawatEveryHour => 'كل ساعة';

  @override
  String get salawatEveryTwoHours => 'كل ساعتين';

  @override
  String salawatShortInterval(String minutes) {
    return 'كل $minutes دقائق';
  }

  @override
  String get salawatEveryThreeHours => 'كل ثلاث ساعات';

  @override
  String get salawatEveryFourHours => 'كل أربع ساعات';

  @override
  String get reminderScheduleFailed =>
      'حُفظ الإعداد، وتعذّرت جدولة التنبيه على الجهاز.';

  @override
  String get reminderPlatformUnavailable =>
      'جدولة التنبيهات غير متاحة على هذا الجهاز.';

  @override
  String get testReminderNow => 'جرّب التذكير الآن';

  @override
  String get editPresetAlarmTime => 'تعديل الوقت';

  @override
  String get guideAlarmsTitle => 'التنبيهات';

  @override
  String get guidePrayerLocation =>
      'اختر مدينتك أو اضغط «استخدم موقعي». يعرض الجدول مواقيت اليوم، ويعرض كرت الرئيسية الصلاة القادمة والوقت المتبقي. استخدم الأسهم لعرض يوم آخر، ومن «إشعارات الصلاة» شغّل أو أوقف إشعارات الصلوات الخمس.';

  @override
  String get guidePrayerAdjustment =>
      'من «إعدادات المواقيت» اختر الصلاة ووقت دخولها اليوم حسب تقويم منطقتك. راجع الوقت المحسوب والمعدّل قبل الحفظ. يُطبّق فرق الدقائق كل يوم، ويمكنك العودة للوقت المحسوب.';

  @override
  String get guidePrayerAdvanced =>
      'يقترح تدبير طريقة الحساب حسب موقعك. من «خيارات متقدمة» يمكنك تغييرها أو تفعيل طريقة العصر الحنفية. تظهر ملاحظة عندما يكون الوقت قابلًا للتقدير.';

  @override
  String get tourPrayerBody =>
      'اختر مدينتك أو استخدم موقعك. يعرض كرت الرئيسية الصلاة القادمة والوقت المتبقي. اضغط عليه للجدول وإعدادات تعديل المواقيت.';

  @override
  String get whatsNewTitle => 'ما الجديد في تدبير؟';

  @override
  String get whatsNewPrayerBody =>
      'تظهر الصلاة القادمة في الرئيسية. بعد اختيار الموقع، تكون إشعارات الصلوات الخمس مفعّلة افتراضيًا. يمكنك إيقاف إشعارات الصلوات الخمس من صفحة المواقيت.';

  @override
  String get whatsNewSalawatBody =>
      'تجد التذكير في «المزيد ← التنبيهات ← الإشعارات». اختر مرة واحدة أو التكرار، ثم اختر قراءة الصيغة أو نغمة الإشعارات.';

  @override
  String get whatsNewOpenPrayer => 'فتح مواقيت الصلاة';

  @override
  String get whatsNewOpenSalawat => 'فتح الإشعارات';

  @override
  String get tourAlertsTitle => 'التنبيهات والإشعارات';

  @override
  String get tourAlertsBody =>
      'من «المزيد ← التنبيهات»، عدّل وقت منبّه جاهز أو أضف منبّهًا. في «الإشعارات»، اضبط تذكير الصلاة على النبي وعلى آله لمرة واحدة أو بالتكرار، واختر قراءة الصيغة أو نغمة الإشعارات.';

  @override
  String get guideAlarmsBody =>
      'شغّل منبّهًا جاهزًا وعدّل وقته من بطاقته، أو اضغط «إضافة تنبيه» لضبط منبّه خاص بك. استخدم «جرّب المنبّه الآن» لسماع الرنين.';

  @override
  String get reminders => 'التنبيهات';

  @override
  String get ayahLinks => 'روابط الآيات';

  @override
  String get backup => 'النسخ الاحتياطي';

  @override
  String get duas => 'الأدعية';

  @override
  String get quranDuas => 'أدعية من القرآن';

  @override
  String get tasbeehAndIstighfar => 'استغفار وتسبيح';

  @override
  String get booksAndBooklets => 'كتب وملازم';

  @override
  String get about => 'عن تَدبِير';

  @override
  String get prayerTimes => 'مواقيت الصلاة';

  @override
  String get prayerCardHint => 'جدول اليوم والصلاة القادمة';

  @override
  String get prayerMyLocation => 'موقعي';

  @override
  String get prayerSetCity => 'اضبط مدينتك لعرض مواقيت الصلاة';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerMethodMakkah => 'أم القرى';

  @override
  String get prayerMethodEgypt => 'الهيئة المصرية للمساحة';

  @override
  String get prayerMethodTurkiye => 'ديانت التركية';

  @override
  String get prayerMethodSingapore => 'سنغافورة';

  @override
  String get prayerMethodKarachi => 'كراتشي';

  @override
  String get prayerMethodNorthAmerica => 'أمريكا الشمالية (ISNA)';

  @override
  String get prayerMethodLeague => 'رابطة العالم الإسلامي';

  @override
  String get prayerMethodJafari => 'الجعفري (معهد ليفا)';

  @override
  String get prayerMethodTehran => 'طهران';

  @override
  String prayerRemaining(String hours, String minutes) {
    return 'متبقي $hours:$minutes';
  }

  @override
  String prayerRemainingMinutes(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$minutes دقيقة',
      few: '$minutes دقائق',
      two: 'دقيقتان',
      one: 'دقيقة',
      zero: 'أقل من دقيقة',
    );
    return 'باقي $_temp0';
  }

  @override
  String prayerRemainingHours(String hours, String minutes) {
    return 'باقي $hours س و$minutes د';
  }

  @override
  String get prayerLocationFailed =>
      'تعذّر تحديد الموقع أو توقيته. اختر مدينتك من القائمة.';

  @override
  String get prayerChangeCity => 'تغيير المكان';

  @override
  String get prayerPreviousDay => 'اليوم السابق';

  @override
  String get prayerNextDay => 'اليوم التالي';

  @override
  String get prayerToday => 'مواقيت اليوم';

  @override
  String get prayerTimesUnavailable =>
      'تعذّر حساب المواقيت لهذا اليوم. راجع إعدادات المكان وطريقة الحساب أو جدولًا محليًا.';

  @override
  String get prayerMayBeEstimated => 'قد يكون الوقت تقديريًا';

  @override
  String get prayerAdjustmentsSkipped =>
      'لم تُطبّق تعديلات الدقائق لهذا اليوم لأنها تتعارض مع ترتيب المواقيت أو الشروق والغروب.';

  @override
  String get prayerAdjustmentsInvalid =>
      'لا يمكن حفظ التعديلات لأنها تتعارض مع ترتيب مواقيت اليوم أو الشروق والغروب. راجع الأوقات المعدّلة.';

  @override
  String get prayerNotifications => 'إشعارات الصلاة';

  @override
  String get prayerNotificationsHelp =>
      'إشعار عند دخول وقت كل صلاة من الصلوات الخمس. تتجدد الجدولة عند فتح التطبيق.';

  @override
  String get prayerNotificationsPermission =>
      'اسمح بإشعارات تدبير من إعدادات الجهاز لتصلك إشعارات الصلاة.';

  @override
  String get prayerNotificationSettings => 'إعدادات الإشعارات';

  @override
  String get prayerExactNotifications => 'السماح بالتوقيت الدقيق';

  @override
  String get prayerExactNotificationsHelp =>
      'بدون هذا الإذن قد يؤخر أندرويد وصول الإشعار.';

  @override
  String prayerNotificationTitle(String prayer) {
    return 'حان وقت صلاة $prayer';
  }

  @override
  String prayerEstimatedNotificationTitle(String prayer) {
    return 'موعد صلاة $prayer قد يكون تقديريًا';
  }

  @override
  String get prayerEstimatedNotice =>
      'قد تُقدَّر بعض المواقيت حسب قاعدة خطوط العرض العالية. قارنها بالجدول المحلي.';

  @override
  String get prayerCalculation => 'طريقة الحساب';

  @override
  String get prayerUpcoming => 'الصلاة القادمة';

  @override
  String get prayerSearchCity => 'ابحث عن مدينة';

  @override
  String get prayerLocating => 'جارٍ تحديد الموقع…';

  @override
  String get prayerUseLocation => 'استخدم موقعي';

  @override
  String get prayerCitiesUnavailable => 'تعذّر تحميل قائمة المدن';

  @override
  String get prayerHanafiAsr => 'طريقة العصر الحنفية';

  @override
  String get prayerPolarEstimate =>
      'التقدير بأقرب يوم مناسب في المناطق القطبية';

  @override
  String get prayerSettings => 'إعدادات المواقيت';

  @override
  String get prayerAdvanced => 'خيارات متقدمة';

  @override
  String get prayerCalculationHelp =>
      'يقترح التطبيق طريقة حسب موقعك. غيّرها إذا كان تقويم منطقتك يعتمد طريقة أخرى. يظهر الفرق عادةً في الفجر والعشاء.';

  @override
  String get prayerHanafiHelp =>
      'يحسب دخول العصر في وقتٍ لاحق وفق الطريقة الحنفية.';

  @override
  String get prayerPolarHelp =>
      'إذا تعذّر الحساب لهذا اليوم، تُقدَّر المواقيت بناءً على أقرب يوم يمكن حسابها فيه.';

  @override
  String get prayerMinuteAdjustment => 'تعديل وقت الصلاة';

  @override
  String get prayerAdjustmentHelp =>
      'اختر وقت دخول الصلاة اليوم حسب تقويم منطقتك. يُطبَّق فرق الدقائق نفسه كل يوم بعد الحفظ.';

  @override
  String prayerCalculatedTime(String time) {
    return 'الوقت المحسوب $time';
  }

  @override
  String prayerAdjustedTime(String base, String adjusted, String minutes) {
    return 'المحسوب $base، بعد التعديل $adjusted ($minutes دقيقة يوميًا)';
  }

  @override
  String get prayerResetAdjustment => 'العودة للوقت المحسوب';

  @override
  String get prayerAdjustmentLimit =>
      'اختر وقتًا في حدود ساعتين من الوقت المحسوب.';

  @override
  String get prayerAdjustmentInvalidTime =>
      'هذا الوقت غير متاح في هذا اليوم. اختر وقتًا آخر.';

  @override
  String get more => 'المزيد';

  @override
  String get tadbeerVerseRef => 'سورة محمد · آية ٢٤';

  @override
  String get tadbeerMessage =>
      'عِش مع القرآن، وتأمّل آياته، وتدبّر معانيها، واربط بين الآيات، ودوّن خواطرك، واستلهم هدايته.';

  @override
  String get surahs => 'السور';

  @override
  String get juzs => 'الأجزاء';

  @override
  String get jumpToPage => 'الانتقال إلى صفحة';

  @override
  String get go => 'انتقال';

  @override
  String get cancel => 'إلغاء';

  @override
  String get options => 'خيارات';

  @override
  String get mushafMap => 'خريطة المصحف';

  @override
  String get mapTab => 'الخريطة';

  @override
  String get reflectionLog => 'سجل التدبر';

  @override
  String get noReflectionsYet => 'لا توجد وقفات تدبر بعد';

  @override
  String get reflectionsEmptyHint =>
      'اضغط مطولاً على آية واختر «وقفة تدبر» لتبدأ سجلك.';

  @override
  String get guidedPathways => 'مسارات التدبر';

  @override
  String get guidedPathwaysHint =>
      'رحلات قصيرة: آية كل يوم مع إضاءة وسؤال تدبر. أتمّ اليوم ليُفتح التالي.';

  @override
  String get completeDay => 'أتممت اليوم';

  @override
  String get pathwayUnlockHint => 'أتمّ وِرد اليوم ليُفتح الذي بعده';

  @override
  String get pathwayComplete => 'أتممت المسار، بارك الله فيك';

  @override
  String get memorization => 'الحفظ والمراجعة';

  @override
  String get memorizationHint =>
      'اختر سورة: تظهر الآية مخفية إلا كلمتها الأولى، استحضرها ثم اكشفها وقيّم نفسك. نعيد عليك ما تحتاجه في الوقت المناسب.';

  @override
  String get nothingDueToday => 'لا مراجعة مستحقة اليوم';

  @override
  String get chooseSurahToMemorize => 'اختر سورة للحفظ';

  @override
  String get tapToReveal => 'اضغط لكشف الآية';

  @override
  String get needsReview => 'أحتاج مراجعة';

  @override
  String get mastered => 'أتقنتها';

  @override
  String get sessionDone => 'أحسنت! انتهت الجلسة';

  @override
  String get reflectOnIt => 'تدبّرها';

  @override
  String get fromMushafStart => 'من أول المصحف';

  @override
  String get setKhatmaPosition => 'تعديل موضعي في الختمة';

  @override
  String get pageNumberLabel => 'رقم الصفحة';

  @override
  String get markPortionDone => 'أتممت ورد اليوم';

  @override
  String get reflectionsThisMonth => 'تدبرات هذا الشهر';

  @override
  String get portionReminderPrompt => 'متى نذكّرك بوردك يومياً؟';

  @override
  String get portionReminderSet => 'سنذكّرك بوردك كل يوم';

  @override
  String get reflectedToday => 'تدبّرتها اليوم، بارك الله فيك';

  @override
  String get memorizedDone => 'تم الحفظ';

  @override
  String get journeyBackupSection => 'الختمة والإحصاءات والحفظ والمسارات';

  @override
  String get dailyJourney => 'رحلة يومية';

  @override
  String get adhkarReminders => 'تذكير الأذكار';

  @override
  String get morningAdhkarReminder => 'أذكار الصباح';

  @override
  String get eveningAdhkarReminder => 'أذكار المساء';

  @override
  String get monthlyReport => 'تقرير الشهر';

  @override
  String get activeDaysLabel => 'يوم نشاط';

  @override
  String get reflectionsLabel => 'وقفة تدبر';

  @override
  String get memorizedLabel => 'آية محفوظة';

  @override
  String get continueWhereYouLeft => 'أكمل من حيث توقفت';

  @override
  String get adhkarKind => 'الأذكار';

  @override
  String get weeklyGoals => 'أهداف الأسبوع';

  @override
  String get editGoals => 'تعديل الأهداف';

  @override
  String get pagesGoal => 'صفحات';

  @override
  String get reflectionsGoal => 'وقفات تدبر';

  @override
  String get focusMode => 'وضع التأمل';

  @override
  String get swipeForNextAyah => 'اسحب للآية التالية';

  @override
  String get myJourney => 'رحلتي مع القرآن';

  @override
  String get startKhatmaTitle => 'ابدأ ختمتك';

  @override
  String get startKhatmaHint =>
      'اختر المدة، وسنقسّم المصحف إلى ورد يومي ونتابع تقدمك تلقائياً.';

  @override
  String get startKhatma => 'ابدأ الختمة';

  @override
  String get cancelKhatma => 'إلغاء الختمة';

  @override
  String get cancelKhatmaConfirm =>
      'سيُحذف تقدم هذه الختمة، ويبقى سجل قراءتك وإحصاءاتك.';

  @override
  String get onTrack => 'ملتزم بالخطة';

  @override
  String get todayPortion => 'ورد اليوم';

  @override
  String get keepReading => 'واصل القراءة';

  @override
  String get streakDays => 'أيام متتالية';

  @override
  String get totalPagesRead => 'صفحة مقروءة';

  @override
  String get khatmasLabel => 'ختمات';

  @override
  String get lastSevenDays => 'آخر ٧ أيام';

  @override
  String get close => 'إغلاق';

  @override
  String get clearText => 'مسح';

  @override
  String get sajdah => 'سجدة تلاوة';

  @override
  String get addNote => 'ملاحظة';

  @override
  String get removeBookmark => 'إزالة الحفظ';

  @override
  String get highlight => 'تمييز';

  @override
  String get removeHighlight => 'إزالة التمييز';

  @override
  String get copy => 'نسخ';

  @override
  String get share => 'مشاركة';

  @override
  String get shareAsImage => 'مشاركة الآية كبطاقة';

  @override
  String get shareImage => 'مشاركة الصورة';

  @override
  String get cardSquare => 'منشور';

  @override
  String get cardStory => 'قصة';

  @override
  String get cardDark => 'داكن';

  @override
  String get cardLight => 'فاتح';

  @override
  String get copiedToClipboard => 'تم نسخ الآية إلى الحافظة';

  @override
  String get newFreeNote => 'ملاحظة حرة';

  @override
  String get noteTitle => 'عنوان الملاحظة';

  @override
  String get noteContent => 'اكتب تدبرك أو ملاحظتك هنا...';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get deleteConfirmTitle => 'تأكيد الحذف';

  @override
  String get deleteConfirmMessage =>
      'هل أنت متأكد من رغبتك في الحذف؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get exportPdf => 'تصدير PDF';

  @override
  String get noNotesYet => 'لا توجد ملاحظات بعد';

  @override
  String get freeNoteLabel => 'ملاحظة حرة';

  @override
  String get ayahNoteLabel => 'تدبر آية';

  @override
  String get goToAyah => 'الذهاب إلى الآية';

  @override
  String get noBookmarksYet => 'لا توجد آيات محفوظة بعد';

  @override
  String get noHighlightsYet => 'لا توجد آيات مميزة بعد';

  @override
  String get bookmarksEmptyHint =>
      'اضغط مطولاً على أي آية في المصحف واختر «حفظ» لتجدها هنا.';

  @override
  String get highlightsEmptyHint =>
      'اضغط مطولاً على أي آية في المصحف واختر «تمييز» لتلوينها.';

  @override
  String get openMushaf => 'فتح المصحف';

  @override
  String get searchGlobalPlaceholder =>
      'ابحث في القرآن، الملاحظات، التدبر، والمزيد...';

  @override
  String get searchAll => 'الكل';

  @override
  String get searchBookmarksHint => 'ابحث في الآيات المحفوظة...';

  @override
  String get searchHighlightsHint => 'ابحث في الآيات المميزة...';

  @override
  String get searchRemindersHint => 'ابحث في التنبيهات...';

  @override
  String get searchNotesHint => 'ابحث في الملاحظات...';

  @override
  String get tadbeerSectionTitle => 'التدبر';

  @override
  String get approvedSourcesTitle => 'المصادر المعتمدة';

  @override
  String get searchInAllSections => 'البحث في جميع الأقسام';

  @override
  String get filterSearchTitle => 'تصفية نطاق البحث';

  @override
  String get selectSearchSection => 'اختر القسم المطلوب للبحث فيه مباشرة';

  @override
  String get noSearchResults => 'لا توجد نتائج مطابقة';

  @override
  String get addReminder => 'إضافة تنبيه';

  @override
  String get editReminder => 'تعديل التنبيه';

  @override
  String get reminderTitle => 'عنوان التنبيه (اختياري)';

  @override
  String get defaultReminderTitle => 'ورد القرآن الكريم';

  @override
  String get reminderTime => 'وقت التنبيه';

  @override
  String get repeatDaily => 'تكرار يومي';

  @override
  String get repeatOnce => 'مرة واحدة';

  @override
  String get selectDays => 'أيام التكرار';

  @override
  String get noRemindersYet => 'لا توجد تنبيهات قراءة مضافة';

  @override
  String get remindersEmptyHint =>
      'أضف تنبيهاً يذكّرك بوِردك اليومي من زر «إضافة تنبيه» في الأسفل.';

  @override
  String get newAyahLink => 'إنشاء رابط آيات';

  @override
  String get addToAyahLink => 'إضافة إلى رابط آيات';

  @override
  String get networkView => 'شبكة';

  @override
  String get orderedView => 'مرتب';

  @override
  String get autoLayout => 'إعادة الترتيب تلقائيًا';

  @override
  String get linkTitle => 'عنوان الرابط / الفكرة';

  @override
  String get linkTitleHint => 'مثال: الصبر عند الشدة';

  @override
  String get linkDescription => 'الملاحظة العامة / الفكرة (اختيارية)';

  @override
  String get linkDescriptionHint =>
      'سجل تأملك أو الفكرة التي تجمع هذه الآيات...';

  @override
  String get addVerse => 'إضافة آية';

  @override
  String get resetToCenter => 'العودة إلى الوسط';

  @override
  String get noAyahLinksYet => 'لا توجد روابط آيات بعد';

  @override
  String get ayahLinksSubtitle =>
      'خريطة شخصية لربط الآيات واستكشاف العلاقات التدبرية';

  @override
  String get exportBackup => 'تصدير نسخة احتياطية';

  @override
  String get restoreBackup => 'استعادة نسخة احتياطية';

  @override
  String get restoreWarningTitle => 'تنبيه هام قبل الاستعادة';

  @override
  String get restoreWarningMessage =>
      'استعادة النسخة الاحتياطية ستستبدل بياناتك الحالية بالكامل ولن تدمجها. هل ترغب بالاستمرار؟';

  @override
  String get confirmRestore => 'استبدال واستعادة';

  @override
  String get saveToDeviceFiles => 'حفظ في ملفات الجهاز';

  @override
  String get shareViaApps => 'مشاركة عبر التطبيقات';

  @override
  String get backupSavedSuccess => 'تم حفظ النسخة الاحتياطية في الملفات بنجاح';

  @override
  String get restoreSuccess => 'تمت استعادة البيانات بنجاح';

  @override
  String get corruptBackupError =>
      'الملف غير صالح أو كلمة المرور غير صحيحة. تم إلغاء الاستعادة لحماية بياناتك.';

  @override
  String get dataSaveFailed =>
      'تعذّر حفظ بعض بياناتك على الجهاز. أعد المحاولة، وإن تكررت المشكلة فصدّر نسخة احتياطية.';

  @override
  String get dataLoadFailed =>
      'تعذّر قراءة بعض بياناتك المحفوظة. لم يُحذف شيء؛ صدّر نسخة احتياطية احتياطاً.';

  @override
  String get corruptItemsSkipped =>
      'تم تخطي عناصر محفوظة تالفة ولم تُحذف من الجهاز.';

  @override
  String get enterBackupPassword =>
      'كلمة مرور التشفير (بدونها يستطيع أي شخص فتح الملف)';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeMode => 'السمة';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get system => 'تلقائي (حسب النظام)';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get fontSize => 'حجم خط المصحف';

  @override
  String get mushafPaperTone => 'لون ورق المصحف';

  @override
  String get paperClassic => 'كلاسيكي';

  @override
  String get paperSepia => 'سيبيا دافئ';

  @override
  String get aboutContent =>
      'تدبير مشروع قرآني يهدف إلى تعزيز التدبّر في آيات الله، ومساعدة المسلم على التأمل في معاني القرآن الكريم، والتفكّر في هداياته، واستحضار أثر آياته في الحياة والعمل بها، لتكون علاقتنا بالقرآن قائمة على التدبّر والفهم والاهتداء، لا على التلاوة وحدها.';

  @override
  String get resumeReading => 'استئناف القراءة';

  @override
  String get quranDuasTitle => 'أدعية من القرآن';

  @override
  String get quranDuasSubtitle =>
      'أدعية الأنبياء والصالحين وخواتيم السور المأثورة في كتاب الله';

  @override
  String get morningEveningAdhkarTitle => 'أذكار الصباح والمساء';

  @override
  String get morningEveningAdhkarSubtitle =>
      'أذكار اليوم والليلة وحصن المسلم مع عدادات تفاعلية';

  @override
  String get ahlulbaytDuasTitle => 'أدعية مأثورة عن أهل البيت';

  @override
  String get ahlulbaytDuasSubtitle =>
      'الصحيفة السجادية ومناجاة وأدعية الأئمة الأطهار';

  @override
  String get sunnahDuasTitle => 'أدعية من السنة النبوية';

  @override
  String get sunnahDuasSubtitle => 'أدعية عن النبي صلى الله عليه وعلى آله';

  @override
  String get jawamiDuasTitle => 'جوامع الدعاء والرجاء';

  @override
  String get jawamiDuasSubtitle =>
      'أدعية جامعة لخيري الدنيا والآخرة والهدى والعافية';

  @override
  String get selectedDuasTitle => 'أدعية مختارة';

  @override
  String get selectedDuasSubtitle =>
      'في الأخلاق والهداية والثبات والتقوى وحسن الخاتمة';

  @override
  String get offlineQuranAndReflection => 'مصحف وتدبّر بدون إنترنت';

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String get searchSurahsHint => 'بحث في السور...';

  @override
  String get allSurahsWithCount => 'جميع السور (١١٤ سورة)';

  @override
  String get verifiedDocumentation => 'توثيق معتمد';

  @override
  String get edit => 'تعديل';

  @override
  String get editNote => 'تعديل الملاحظة';

  @override
  String get tadbeerPause => 'وقفة تدبر';

  @override
  String get ayahLink => 'رابط آيات';

  @override
  String get exportTadbeerJournal => 'تصدير دفتر التدبر والخواطر';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get doNotShowAgain => 'لا تظهر لي هذه النافذة مرة أخرى';

  @override
  String get curatedPathways => 'المسارات التدبرية المقترحة';

  @override
  String get searchAyahLinksHint => 'ابحث في روابط الآيات أو السور...';

  @override
  String get noAyahLinkSearchResults => 'لا توجد نتائج مطابقة لبحثك';

  @override
  String get tryAnotherAyahLinkSearch => 'جرّب البحث بكلمة أخرى أو اسم سورة';

  @override
  String get importPathway => 'استيراد المسار';

  @override
  String get editTitleAndDescription => 'تعديل العنوان والوصف';

  @override
  String get deleteAyahLink => 'حذف الرابط';

  @override
  String get typographyAndReading => 'الخط والقراءة';

  @override
  String get quranFontFamily => 'نوع خط المصحف';

  @override
  String get resetToDefault => 'إعادة للوضع الافتراضي';

  @override
  String get applicationSection => 'التطبيق';

  @override
  String get dataSection => 'البيانات';

  @override
  String get dailyRemindersSubtitle => 'تنبيهات الورد اليومي ومواعيد القراءة';

  @override
  String get backupSubtitle => 'تصدير واستعادة ملفات مشفرة بدون اتصال';

  @override
  String get resetData => 'إعادة تعيين البيانات';

  @override
  String get resetDataSubtitle =>
      'حذف الملاحظات والمحفوظات والتمييزات واستعادة الإعدادات الأصلية';

  @override
  String get confirmReset => 'تأكيد إعادة التعيين';

  @override
  String get resetSuccess => 'تمت إعادة تعيين البيانات بنجاح';

  @override
  String get resetWarningMessage =>
      'هل أنت متأكد من رغبتك في حذف جميع الملاحظات والمحفوظات والتمييزات وعدادات التسبيح وتقدم الختمة والحفظ واستعادة الإعدادات الأصلية للتطبيق؟\n\nلا يمكن التراجع عن هذا الإجراء إلا إذا كانت لديك نسخة احتياطية سابقة.';

  @override
  String get sourcesAndCredits => 'المصادر والتوثيق المعتمد:';

  @override
  String get openSourceLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPolicyTitle => 'ميثاق الخصوصية والأمان';

  @override
  String get privacyPolicySubtitle => 'التزام بحماية بياناتك دون خوادم أو تتبع';

  @override
  String get alertType => 'طريقة التنبيه:';

  @override
  String get notificationAlert => 'إشعار';

  @override
  String get notificationSubtitle => 'إشعار عادي في الشريط';

  @override
  String get alarmAlert => 'منبه';

  @override
  String get alarmSubtitle => 'رنين مستمر كالمنبه';

  @override
  String get repeatMode => 'نوع التكرار:';

  @override
  String get daySat => 'سبت';

  @override
  String get daySun => 'أحد';

  @override
  String get dayMon => 'إثنين';

  @override
  String get dayTue => 'ثلاثاء';

  @override
  String get dayWed => 'أربعاء';

  @override
  String get dayThu => 'خميس';

  @override
  String get dayFri => 'جمعة';

  @override
  String get testAlertTooltip => 'تجربة الإشعار أو المنبه الآن';

  @override
  String get testNotificationNow => 'تجربة إشعار الآن';

  @override
  String get testAlarmNow => 'جرّب المنبّه الآن';

  @override
  String get testAlarmSentSuccess =>
      'تم إطلاق منبه تجريبي الآن — تفقد الإشعارات لإيقافه';

  @override
  String get testNotificationSentSuccess =>
      'تم إرسال إشعار تجريبي الآن — تفقد شريط الإشعارات';

  @override
  String get testAlertPermissionError =>
      'تعذر إرسال التنبيه، يرجى التأكد من تفعيل أذونات الإشعارات في إعدادات الجهاز';

  @override
  String get specificDays => 'أيام محددة';

  @override
  String get exportBackupSubtitle =>
      'اختر البيانات التي ترغب بتضمينها في النسخة المشفرة (.quranbackup):';

  @override
  String get restoreBackupSubtitle =>
      'استعادة البيانات من ملف .quranbackup محفوظ سابقًا. تُستبدل البيانات الحالية بالكامل بعد التحقق من سلامة التشفير وصحة الملف.';

  @override
  String get restoreFailed => 'فشلت الاستعادة';

  @override
  String get selectBackupLocation => 'اختر موقع حفظ النسخة الاحتياطية';

  @override
  String get backupCreateFailed => 'فشل إنشاء النسخة الاحتياطية';

  @override
  String get viewAyah => 'عرض الآية';

  @override
  String get duaCopiedSuccess => 'تم نسخ نص الدعاء بنجاح';

  @override
  String get noDuasFound => 'لا توجد أدعية مطابقة لبحثك';

  @override
  String get allDuasFilter => 'الكل';

  @override
  String get morningAdhkar => 'أذكار الصباح';

  @override
  String get eveningAdhkar => 'أذكار المساء';

  @override
  String get resetCounters => 'إعادة ضبط العدادات';

  @override
  String get adhkarCountersResetSuccess => 'تمت إعادة ضبط عدادات الأذكار';

  @override
  String get dhikrCopiedSuccess => 'تم نسخ نص الذكر الشريف بنجاح';

  @override
  String get copyDhikr => 'نسخ نص الذكر';

  @override
  String get completed => 'اكتمل';

  @override
  String get once => 'مرة واحدة';

  @override
  String get searchAhlulbaytHint =>
      'ابحث في أدعية أهل البيت والصحيفة السجادية...';

  @override
  String get ahlulbaytDuasScreenTitle => 'أدعية أهل البيت عليهم السلام';

  @override
  String get copyFullDua => 'نسخ الدعاء كاملاً';

  @override
  String get fullDuaCopiedSuccess => 'تم نسخ نص الدعاء كاملاً إلى الحافظة';

  @override
  String get decreaseFontSize => 'تصغير الخط';

  @override
  String get increaseFontSize => 'تكبير الخط';

  @override
  String get fullAuthenticText => 'نص كامل ومأثور';

  @override
  String get copyDuaTooltip => 'نسخ نص الدعاء';

  @override
  String get tableOfContents => 'فهرس المباحث';

  @override
  String get previousSection => 'المبحث السابق';

  @override
  String get nextSection => 'المبحث التالي';

  @override
  String get previousDua => 'الدعاء السابق';

  @override
  String get nextDua => 'الدعاء التالي';

  @override
  String get shareFile => 'مشاركة الملف';

  @override
  String get copyContent => 'نسخ المحتوى';

  @override
  String get preparingDocument => 'جاري تجهيز وعرض الملزمة...';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get openAndReadPdf => 'فتح ومطالعة ملف PDF';

  @override
  String get noTextContentAvailable =>
      'لا يتوفر محتوى نصي لهذه الملزمة حالياً.';

  @override
  String get verifiedPamphletPdf => 'ملزمة موثقة • PDF';

  @override
  String get directTextReading => 'قراءة نصية مباشرة';

  @override
  String get textCopied => 'تم نسخ النص إلى الحافظة بنجاح.';

  @override
  String get fileNotFound => 'الملف غير موجود على الجهاز.';

  @override
  String get noTextContent => 'لا يوجد محتوى نصي.';

  @override
  String get textFile => 'ملف نصي';

  @override
  String get openInQuran => 'فتح في المصحف';

  @override
  String get editVerseNote => 'تعديل الملاحظة';

  @override
  String get removeVerseFromLink => 'إزالة من الرابط';

  @override
  String get removeAyahFromLinkTitle => 'إزالة الآية من الرابط';

  @override
  String get reflectionNote => 'ملاحظة التدبر';

  @override
  String get reflectionNoteColon => 'ملاحظة التدبر:';

  @override
  String get ayahReflectionNoteTitle => 'ملاحظة التدبر على الآية';

  @override
  String get ayahReflectionNoteHint => 'اكتب تدبرك أو الرابط الذي لاحظته...';

  @override
  String get noAyahsAddedToLink => 'لم تتم إضافة أي آيات لهذا الرابط بعد';

  @override
  String get addAyahsToBuildMap =>
      'أضف الآيات التي لاحظت ارتباطها لبناء خريطتك التدبرية';

  @override
  String get addAyah => 'إضافة آية';

  @override
  String get previous => 'السابق';

  @override
  String get next => 'التالي';

  @override
  String get allCategories => 'الكل';

  @override
  String get istighfar => 'الاستغفار';

  @override
  String get tasbeeh => 'التسبيح';

  @override
  String get browseAllFormulas => 'استعراض كل الصيغ';

  @override
  String get resetCycleCounter => 'تصفير عداد الدورة';

  @override
  String get resetCycleCounterTitle => 'تصفير عداد الدورة؟';

  @override
  String get resetCycleCounterConfirm =>
      'سيتم إعادة عداد الدورة الحالية إلى الصفر مع الحفاظ التام على مجموعك الإجمالي المحفوظ.';

  @override
  String get resetCycleAction => 'تصفير الدورة';

  @override
  String get tapAnywhereToCount => 'انقر في أي مكان للعدّ';

  @override
  String get freeCount => 'عدّ حر';

  @override
  String get countSettings => 'ضبط العدّ';

  @override
  String get freeCountOpen => 'عدّ حر (مفتوح)';

  @override
  String get autoAdvanceUponCompletion => 'التبديل التلقائي عند اكتمال الورد';

  @override
  String get lifetimeTotalCount => 'المجموع الكلي المحفوظ';

  @override
  String get copyDhikrTooltip => 'نسخ نص الذكر';

  @override
  String get dhikrCopied => 'تم نسخ نص الذكر إلى الحافظة بنجاح.';

  @override
  String get tasbeehAndIstighfarFormulas => 'صيغ الاستغفار والتسبيح';

  @override
  String get searchDhikrHint => 'ابحث في نصوص الأذكار...';

  @override
  String get noMatchingFormulas => 'لا توجد صيغ مطابقة للبحث';

  @override
  String get swipeOrTapToChange => 'اسحب أفقياً أو انقر للتبديل';

  @override
  String get nextDhikr => 'الذكر التالي';

  @override
  String get previousDhikr => 'الذكر السابق';

  @override
  String get autoCount => 'عدّ تلقائي';

  @override
  String get stopAutoCount => 'إيقاف';

  @override
  String get decreasePace => 'تسريع الوتيرة';

  @override
  String get increasePace => 'إبطاء الوتيرة';

  @override
  String get booksSectionEmpty => 'قسم الكتب والملازم فارغ حالياً';

  @override
  String get booksSectionEmptyDescription =>
      'لم تتم إضافة أي أقسام أو كتب في ملفات التطبيق حتى الآن.';

  @override
  String pageNumber(String page) {
    return 'صفحة $page';
  }

  @override
  String juzNumber(String juz) {
    return 'الجزء $juz';
  }

  @override
  String hizbNumber(String hizb) {
    return 'الحزب $hizb';
  }

  @override
  String pagesTouched(String n) {
    return 'صفحات لك فيها أثر: $n من ٦٠٤';
  }

  @override
  String daysOfTotal(String a, String b) {
    return '$a / $b أيام';
  }

  @override
  String dayN(String n) {
    return 'اليوم $n';
  }

  @override
  String versesMemorized(String n) {
    return 'آيات محفوظة: $n';
  }

  @override
  String reviewToday(String n) {
    return 'مراجعة اليوم ($n)';
  }

  @override
  String versesOfTotal(String a, String b) {
    return '$a / $b';
  }

  @override
  String sessionSummary(String a, String b) {
    return 'أتقنت $a من $b آية. سنعيد عليك الباقي غداً.';
  }

  @override
  String fromMyPosition(String page) {
    return 'من موضعي (ص $page)';
  }

  @override
  String reachedPage(String page) {
    return 'أتممت حتى صفحة $page';
  }

  @override
  String startsAtPage(String page) {
    return 'تبدأ من صفحة $page';
  }

  @override
  String portionReminderTitle(String pages) {
    return 'ورد الختمة: $pages صفحة';
  }

  @override
  String chapterN(String n) {
    return 'الفصل $n';
  }

  @override
  String daysCount(int count, String d) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$d يوم',
      many: '$d يومًا',
      few: '$d أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String pagesPerDayHint(String n) {
    return 'وردك اليومي: $n صفحة';
  }

  @override
  String completedKhatmas(String n) {
    return 'أتممت $n ختمة، بارك الله فيك';
  }

  @override
  String khatmaInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return 'ختمة في $_temp0';
  }

  @override
  String dayOfPlan(String d, String total) {
    return 'اليوم $d من $total';
  }

  @override
  String pagesOfTarget(String a, String b) {
    return '$a / $b صفحة';
  }

  @override
  String continueFromPage(String p) {
    return 'أكمل من صفحة $p';
  }

  @override
  String ayahCount(String count) {
    return '$count آية';
  }

  @override
  String versesCount(String count) {
    return '$count آيات';
  }

  @override
  String duasCountBadge(String count) {
    return '$count دعاء';
  }

  @override
  String adhkarCountBadge(String count) {
    return '$count ذكر';
  }

  @override
  String readingPosition(String surahName, String page) {
    return 'سورة $surahName · صفحة $page';
  }

  @override
  String ayahReference(String surahName, String ayahNumber) {
    return 'سورة $surahName · الآية $ayahNumber';
  }

  @override
  String surahTitle(String surahName) {
    return 'سورة $surahName';
  }

  @override
  String ayahTitle(String ayahNumber) {
    return 'الآية $ayahNumber';
  }

  @override
  String pageAbbr(String page) {
    return 'ص $page';
  }

  @override
  String juzAbbr(String juz) {
    return 'ج $juz';
  }

  @override
  String ayahsCount(String count) {
    return '$count آية';
  }

  @override
  String wordSearchResultsCount(String count) {
    return 'النتائج: $count كلمة';
  }

  @override
  String surahAyahPageReference(
    String surahName,
    String ayahNumber,
    String page,
  ) {
    return 'سورة $surahName · آية $ayahNumber · ص $page';
  }

  @override
  String linkedAyahsCount(String count) {
    return '$count آيات مرتبطة';
  }

  @override
  String reminderScheduledSuccess(String mode) {
    return 'تم حفظ وجدولة التنبيه ($mode) بنجاح';
  }

  @override
  String errorSavingFile(String err) {
    return 'خطأ أثناء حفظ الملف: $err';
  }

  @override
  String dhikrIndex(String index) {
    return 'ذكر $index';
  }

  @override
  String remainingCount(String count) {
    return 'باقٍ $count';
  }

  @override
  String ahlulbaytDuasCountBadge(String count) {
    return '$count دعاء مأثور';
  }

  @override
  String searchGeneralDuasHint(String title) {
    return 'ابحث في $title...';
  }

  @override
  String generalDuasCountBadge(String count) {
    return '$count دعاء مبارك';
  }

  @override
  String duaIndex(String index) {
    return 'دعاء $index';
  }

  @override
  String bookIndexPrefix(String title) {
    return 'فهرس: $title';
  }

  @override
  String pageOfTotal(String page, String total) {
    return 'صفحة $page من $total';
  }

  @override
  String sectionOfTotal(String section, String total) {
    return 'المبحث $section من $total';
  }

  @override
  String searchSectionHint(String name) {
    return 'ابحث في محتويات وعناوين $name...';
  }

  @override
  String fullSectionsCount(String count) {
    return '$count مباحث كاملة';
  }

  @override
  String fileShareError(String error) {
    return 'تعذر مشاركة أو فتح الملف: $error';
  }

  @override
  String removeAyahFromLinkConfirm(String ayah, String surah) {
    return 'هل تريد إزالة الآية $ayah من سورة $surah من هذا الرابط؟';
  }

  @override
  String targetCount(String target) {
    return 'الهدف: $target';
  }

  @override
  String countTimes(String count) {
    return '$count مرة';
  }

  @override
  String formulaXOfY(String current, String total) {
    return 'صيغة $current من $total';
  }

  @override
  String allFormulasCount(String total) {
    return 'كل الصيغ ($total)';
  }

  @override
  String targetReachedAuto(String target) {
    return 'ما شاء الله! أتممت الورد ($target). تم الانتقال تلقائياً إلى الذكر التالي.';
  }

  @override
  String targetReached(String target) {
    return 'ما شاء الله! أتممت الورد المستهدف ($target) بنجاح.';
  }

  @override
  String smartPaceSeconds(String seconds) {
    return 'إيقاع $seconds ث';
  }

  @override
  String portionLeftTitle(String pages) {
    return 'بقي من وردك اليوم $pages صفحة';
  }

  @override
  String get portionLeftBody => 'أكمل ختمتك من حيث توقفت';

  @override
  String get adhkarSetCompleted => 'أتممت الأذكار، واحتُسب يومك في رحلتك';

  @override
  String get mushafStyleTitle => 'طريقة عرض المصحف';

  @override
  String get mushafStyleMadinah => 'مصحف المدينة';

  @override
  String get mushafStyleText => 'نص متدفق';

  @override
  String get mushafStyleAyahs => 'آية تحت آية';

  @override
  String get widgetPortionDone => 'أتممت ورد اليوم';

  @override
  String get widgetAyahTitle => 'آية للتدبّر';

  @override
  String get themePickerTitle => 'اختر مظهر التطبيق';

  @override
  String get themePickerHint => 'يمكنك تغييره متى شئت من الإعدادات';

  @override
  String get themePickerStart => 'ابدأ';

  @override
  String get themeAuto => 'تلقائي';

  @override
  String get addVerseTitle => 'إضافة آية إلى الرابط';

  @override
  String get addVerseSearchHint => 'ابحث بنص الآية أو اكتب: البقرة ٢٥٥';

  @override
  String get addVerseFromSaved => 'من محفوظاتك';

  @override
  String get addVersePickBySurah => 'اختيار بالسورة ورقم الآية';

  @override
  String get addVerseSurah => 'السورة';

  @override
  String get addVerseAyah => 'الآية';

  @override
  String get addVerseNote => 'ملاحظة (اختيارية)';

  @override
  String get addVerseAlready => 'مضافة إلى هذا الرابط';

  @override
  String get addVerseAction => 'إضافة إلى الرابط';

  @override
  String get addVerseChange => 'تغيير';

  @override
  String get addVerseNoResults => 'لا توجد نتائج';

  @override
  String get addVerseSearchSurah => 'ابحث باسم السورة أو رقمها';

  @override
  String get mushafStyleMadinahHint =>
      'صفحات مطابقة للمصحف المطبوع، وعند التكبير تلتفّ الأسطر.';

  @override
  String get mushafStyleTextHint => 'نص متدفق بالخط الذي تختاره.';

  @override
  String get mushafStyleAyahsHint => 'كل آية في سطر جديد، بالخط الذي تختاره.';

  @override
  String get khatmaStartNow => 'ابدأ الآن';

  @override
  String get askNameTitle => 'ما اسمك؟';

  @override
  String get askNameHint => 'نناديك به في التذكيرات والإشعارات.';

  @override
  String get askNameField => 'اسمك';

  @override
  String get skipStep => 'تخطّي';

  @override
  String get yourName => 'اسمك';

  @override
  String get yourNameNotSet => 'لم يُحدَّد';

  @override
  String get reminderQuranBody => 'حان وقت تلاوة وتدبّر القرآن الكريم';

  @override
  String get reminderAdhkarBody => 'حان وقت الأذكار، ذكّر قلبك بالله';

  @override
  String get myReflections => 'وقفاتي';

  @override
  String get reflectionsAll => 'الكل';

  @override
  String get reflectionsCommitments => 'ما التزمت به';

  @override
  String get noReflectionsHint => 'اضغط على آية في المصحف واختر «وقفة تدبر».';

  @override
  String get noCommitmentsYet =>
      'ما تكتبه جواباً عن «ما العمل الذي تدعوك إليه هذه الآية؟» يظهر هنا.';

  @override
  String get commitmentDid => 'فعلته';

  @override
  String get commitmentNotYet => 'ليس بعد';

  @override
  String get commitmentPending => 'باقٍ';

  @override
  String commitmentSaidAt(String reference) {
    return 'قلتَ عند $reference:';
  }

  @override
  String get commitmentQuestion => 'هل فعلته؟';

  @override
  String get saveToPhotos => 'حفظ في الصور';

  @override
  String get cardSaved => 'حُفظت البطاقة في الصور';

  @override
  String get cardSaveFailed => 'تعذّر حفظ البطاقة';

  @override
  String get cardSaveDenied => 'اسمح لتدبير بإضافة الصور من إعدادات الجهاز';

  @override
  String get continueReflection => 'تابع وقفتك';

  @override
  String get markAyah => 'علامة';

  @override
  String get unmarkAyah => 'إزالة العلامة';

  @override
  String get chooseSurah => 'اختر السورة';

  @override
  String get searchSurahHint => 'ابحث باسم السورة أو رقمها';

  @override
  String get enlargeText => 'حجم الخط';

  @override
  String get textSmaller => 'تصغير الخط';

  @override
  String get textLarger => 'تكبير الخط أكثر';

  @override
  String get defaultTextSize => 'الحجم الافتراضي';

  @override
  String reflectionsCount(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown وقفة',
      few: '$shown وقفات',
      two: 'وقفتان',
      one: 'وقفة واحدة',
    );
    return '$_temp0';
  }

  @override
  String streakAtRiskTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لا تقطع سلسلتك: $n يومًا متتاليًا',
      few: 'لا تقطع سلسلتك: $n أيام متتالية',
      two: 'لا تقطع سلسلتك: يومان متتاليان',
      one: 'لا تقطع سلسلتك: يوم واحد حتى الآن',
    );
    return '$_temp0';
  }

  @override
  String get streakAtRiskBody => 'صفحة واحدة أو وقفة تدبر تكفي لتبقى السلسلة';

  @override
  String get streakReminder => 'نبّهني قبل أن تنقطع السلسلة';

  @override
  String get streakReminderOff => 'تنبيه مسائي إن لم تقرأ شيئًا في يومك';

  @override
  String streakReminderAt(String time) {
    return 'كل مساء $time إن لم تقرأ بعد';
  }

  @override
  String get streakReminderPrompt => 'متى نذكّرك إن لم تقرأ في يومك؟';

  @override
  String get qibla => 'اتجاه القبلة';

  @override
  String get qiblaUpdateLocation => 'تحديث موقعي';

  @override
  String get qiblaLocating => 'نحدد موقعك…';

  @override
  String get qiblaFacing => 'أنت متجه إلى القبلة';

  @override
  String qiblaTurnRight(String deg) {
    return 'استدر يمينًا $deg°';
  }

  @override
  String qiblaTurnLeft(String deg) {
    return 'استدر يسارًا $deg°';
  }

  @override
  String get qiblaFromNorth => 'من الشمال';

  @override
  String get qiblaKmToMakkah => 'كم إلى مكة المكرمة';

  @override
  String get qiblaFromHere => 'حسب موقعك الحالي';

  @override
  String get qiblaFromLastLocation => 'حسب آخر موقع معروف لك';

  @override
  String get qiblaNoCompass =>
      'لا توجد بوصلة في جهازك: وجّه أعلى الجهاز نحو الشمال، والقبلة حيث علامة الكعبة';

  @override
  String get qiblaCalibrate =>
      'إن بدا الاتجاه غير دقيق فحرّك الجهاز في الهواء على شكل ٨، وابتعد عن المعادن والأجهزة';

  @override
  String get qiblaLocationOff =>
      'خدمة الموقع متوقفة في جهازك. شغّلها لنحسب اتجاه القبلة';

  @override
  String get qiblaTurnOnLocation => 'تشغيل الموقع';

  @override
  String get qiblaNeedsLocation =>
      'نحتاج موقعك التقريبي لنحسب اتجاه القبلة، ولا يُرسل إلى أي مكان';

  @override
  String get qiblaAllowLocation => 'السماح بالموقع';

  @override
  String get qiblaOpenSettings => 'فتح الإعدادات';

  @override
  String get qiblaLocationFailed =>
      'تعذّر تحديد موقعك. تأكد من تشغيل الموقع وحاول مرة أخرى';

  @override
  String get qiblaNorth => 'ش';

  @override
  String get qiblaEast => 'ق';

  @override
  String get qiblaSouth => 'ج';

  @override
  String get qiblaWest => 'غ';

  @override
  String get listen => 'استماع';

  @override
  String get audioSettings => 'إعدادات التلاوة';

  @override
  String get reciterLabel => 'القارئ';

  @override
  String get lowerQuality => 'جودة أقل';

  @override
  String get repeatEachAyah => 'تكرار كل آية';

  @override
  String get pauseAfterAyah => 'وقفة تدبر بعد كل آية';

  @override
  String get noPause => 'بلا وقفة';

  @override
  String secondsShort(String n) {
    return '$n ث';
  }

  @override
  String get audioFailed => 'تعذّر تشغيل التلاوة. تحقّق من اتصالك بالإنترنت';

  @override
  String audioPlayerMissing(String command) {
    return 'التلاوة على لينكس تحتاج مكتبة mpv. ثبّتها ثم أعد فتح التطبيق:\n$command';
  }

  @override
  String get nextAyah => 'الآية التالية';

  @override
  String get previousAyah => 'الآية السابقة';

  @override
  String get playAudio => 'تشغيل';

  @override
  String get pauseAudio => 'إيقاف مؤقت';

  @override
  String get stopAudio => 'إيقاف التلاوة';

  @override
  String get resting => 'وقفة تدبر…';

  @override
  String get audioSource =>
      'التلاوات من شبكة Islamic Network ‏(alquran.cloud)، وتحتاج اتصالًا بالإنترنت';

  @override
  String get recitationDownloads => 'تنزيل التلاوات';

  @override
  String get downloadForOffline => 'تنزيل للاستماع دون إنترنت';

  @override
  String get downloadedLabel => 'منزّلة على جهازك';

  @override
  String get downloadFailed => 'تعذّر التنزيل، حاول مرة أخرى';

  @override
  String surahNotDownloaded(String surah) {
    return '$surah غير منزّلة كاملة';
  }

  @override
  String get downloadSurahThenListen => 'تنزيل السورة ثم استماع';

  @override
  String get listenOnline => 'استماع من الإنترنت';

  @override
  String get hideDownload => 'إخفاء';

  @override
  String surahDownloadComplete(String surah) {
    return 'اكتمل تنزيل $surah';
  }

  @override
  String get downloadingRecitation => 'جارٍ التنزيل…';

  @override
  String get rememberMyChoice => 'تذكّر اختياري';

  @override
  String get rememberMyChoiceHint => 'يمكنك تغييره من إعدادات التلاوة';

  @override
  String get whenNotDownloaded => 'عند الاستماع إلى ما لم يُنزّل';

  @override
  String get askEachTime => 'اسألني كل مرة';

  @override
  String get downloadSurah => 'تنزيل السورة';

  @override
  String get cancelDownload => 'إيقاف التنزيل';

  @override
  String get deleteDownload => 'حذف التنزيل';

  @override
  String get deleteAllDownloads => 'حذف كل التنزيلات';

  @override
  String deleteAllDownloadsConfirm(String name) {
    return 'ستُحذف كل سور $name المنزّلة من جهازك.';
  }

  @override
  String downloadsSize(String size) {
    return 'على جهازك: $size ميجابايت';
  }

  @override
  String get downloadJuzAmma => 'تنزيل جزء عمّ';

  @override
  String get downloadsHint =>
      'السور المنزّلة تُسمع دون إنترنت، وما لم يُنزَّل يُسمع مباشرة عند الاتصال.';

  @override
  String get mushaf => 'المصحف';

  @override
  String get appColorTheme => 'لون التطبيق';

  @override
  String get sourcesAndCreditsDetails =>
      '• نص القرآن الكريم: مشروع تنزيل (Tanzil Project - https://tanzil.net) بالنص العثماني المعتمد برخصة المشاع الإبداعي (CC BY 3.0 — يُمنع التعديل).\n• الخطوط القرآنية المفتوحة المصدر: خط شهرزاد الجديد (Scheherazade New)، خط نوتو نسخ (Noto Naskh Arabic)، خط هرمتان (Harmattan)، خط لطيف (Lateef)، وخط أميري القرآني (AmiriQuran & Amiri) برخصة الخطوط المفتوحة SIL Open Font License 1.1.\n• مكتبة الكتب والملازم التدبرية: ملازم هدي القرآن الكريم للسيد حسين بدر الدين الحوثي (91 ملزمة موثقة كاملة).\n• الأدعية والأذكار والتسبيح: 91 دعاءً قرآنياً مرتبة حسب المصحف، وحصن المسلم لأذكار الصباح والمساء، وباقة الاستغفار والتسبيح (49 صيغة مأثورة موثقة)، وأدعية أهل البيت والسنة النبوية الشريفة.\n• ترخيص التطبيق: مشروع مفتوح المصدر بالكامل تحت رخصة MIT License.\n• الخصوصية والأمان المحلي: بياناتك على جهازك، بلا حساب ولا خوادم ولا تتبع ولا إعلانات. الإنترنت للتلاوة المسموعة والتحقق من التحديثات فقط، والموقع التقريبي لاتجاه القبلة فقط، والنسخ الاحتياطية مشفّرة بمعيار AES-256.\n• خط مصحف المدينة: Digital Khatt (أمين عنان وTarteel) برخصة SIL OFL 1.1، ونص صفحاته وتخطيط أسطرها من مشروع DigitalKhatt (MIT).\n• التلاوات: Islamic Network، والحقوق للقرّاء أو ورثتهم.\n• اثنا عشر دعاءً من الصحيفة السجادية: ويكي مصدر (CC BY-SA 4.0).\n• قائمة المصادر والتراخيص كاملة: https://github.com/Abdullah1x2x/Tadbeer/blob/main/THIRD_PARTY_NOTICES.md';

  @override
  String get unsavedChanges => 'تغييرات غير محفوظة';

  @override
  String get discardChangesConfirm =>
      'هل تريد مغادرة المحرر وتجاهل التعديلات غير المحفوظة؟';

  @override
  String get discard => 'تجاهل والخروج';

  @override
  String get cannotSaveAnEmptyNote => 'لا يمكن حفظ ملاحظة فارغة';

  @override
  String get editAyahReflection => 'تعديل تدبر الآية';

  @override
  String get unsaved => 'غير محفوظ';

  @override
  String get saved => 'محفوظ';

  @override
  String get reflectionTitleOptional => 'عنوان التدبر (اختياري)...';

  @override
  String get instantSecureLocalSave => 'حفظ محلي فوري وآمن';

  @override
  String get bookmarkRemoved => 'تم حذف الفاصلة المرجعية';

  @override
  String get undo => 'تراجع';

  @override
  String get booksBooklets => 'الملازم والكتب';

  @override
  String get searchEmptyHint =>
      'اكتب كلمة أو اسم سورة أو ابحث بالجذر اللغوي (مثال: جذر صبر)';

  @override
  String get sectionHasNoItems => 'لا توجد عناصر محفوظة في هذا القسم بعد';

  @override
  String get systemTheme => 'تلقائي';

  @override
  String get lightThemeExplanation =>
      'الوضع النهاري: خلفية ورقية هادئة مع لمسات كحلية وذهبية لقراءة نهارية مريحة وواضحة.';

  @override
  String get darkThemeExplanation =>
      'الوضع الليلي: ألوان كحلية ليلية مع لمسات ذهبية صُممت خصيصاً لتقليل إجهاد النظر والسطوع أثناء التلاوة والتدبر الطويل.';

  @override
  String get privacyOfflineTitle => 'يعمل دون إنترنت';

  @override
  String get privacyOfflineBody =>
      'كل ميزات التطبيق تعمل على جهازك دون اتصال ودون خوادم. ويُستخدم الإنترنت فقط لتشغيل التلاوة أو تنزيلها حين تطلبها، ولا يُرسل معها شيء من بياناتك.';

  @override
  String get privacyNoDataTitle => 'عدم جمع أي بيانات شخصية';

  @override
  String get privacyNoDataBody =>
      'لا يجمع التطبيق ولا يسجل ولا يشارك أي بيانات شخصية، أو معرّفات أجهزة، أو سجلات قراءة، أو إحصاءات استخدام مع أي طرف خارجي على الإطلاق.';

  @override
  String get privacyStorageTitle => 'تخزين محلي وتشفير عالي (AES-256)';

  @override
  String get privacyStorageBody =>
      'تُحفظ ملاحظاتك ووقفاتك التدبرية في قاعدة بيانات SQLite على جهازك فقط، ولا تُرفع إلى نسخ Google الاحتياطي. والنسخ الاحتياطية (.quranbackup) تُشفّر بكلمة مرورك بمعيار AES-256-CBC، وتُوقّع بـ HMAC-SHA256 فيُكشف أي تعديل عليها.';

  @override
  String get privacyPermissionsTitle => 'استخدام محدد للأذونات';

  @override
  String get privacyPermissionsBody =>
      'الإشعارات لتذكيرات الورد والأذكار التي تضبطها بنفسك، دون أي إشعارات ترويجية. والموقع التقريبي لاتجاه القبلة فقط، ويُحسب على جهازك. وحفظ الصور لحفظ بطاقات الآيات حين تطلب ذلك.';

  @override
  String get privacyNoAdsTitle => 'خلو تام من الإعلانات والمتتبعات';

  @override
  String get privacyNoAdsBody =>
      'التطبيق خالٍ بنسبة 100% من أي منصات إعلانية أو حزم تتبع أو أدوات تحليل أداء خارجية.';

  @override
  String get privacyOpenSourceBody =>
      'تطبيق «تَدبِير» مشروع مفتوح المصدر بالكامل تحت رخصة MIT، ورمزه المصدري متاح للمراجعة والتدقيق العام على GitHub.';

  @override
  String get createLinkWithVerseHint =>
      'إنشاء رابط جديد وربط هذه الآية به مباشرة';

  @override
  String get alreadyAdded => 'مضافة بالفعل';

  @override
  String get editAyahLink => 'تعديل رابط الآيات';

  @override
  String get titleRequired => 'يرجى إدخال عنوان الرابط';

  @override
  String get create => 'إنشاء';

  @override
  String get reflectionNoteCard => 'كرت ملاحظة تدبرية';

  @override
  String get noteCopiedToClipboard => 'تم نسخ نص الملاحظة إلى الحافظة';

  @override
  String get copyText => 'نسخ النص';

  @override
  String get deleteNote => 'حذف الملاحظة';

  @override
  String get myNote => 'ملاحظتي';

  @override
  String get reflectionNoteLabel => 'كرت ملاحظة تدبرية';

  @override
  String get remove => 'إزالة';

  @override
  String get editNoteCard => 'تعديل كرت الملاحظة';

  @override
  String get titleOptional => 'عنوان الملاحظة (اختياري)';

  @override
  String get noteContentHint => 'نص الملاحظة...';

  @override
  String get deleteNoteCard => 'حذف كرت الملاحظة';

  @override
  String get deleteNoteCardConfirm => 'هل أنت متأكد من حذف كرت هذه الملاحظة؟';

  @override
  String get addNoteCard => 'إضافة كرت ملاحظة';

  @override
  String get addNoteCardHint =>
      'سجّل ملاحظتك أو تدبرك ككرت مستقل في هذا الرابط:';

  @override
  String get noteTitleOptional => 'عنوان الملاحظة (اختياري)';

  @override
  String get noteCardAddedSuccessfully => 'تمت إضافة كرت الملاحظة بنجاح';

  @override
  String get linkNotFound => 'الرابط غير موجود أو تم حذفه';

  @override
  String get addNoteShort => 'إضافة ملاحظة';

  @override
  String get searchQuranicSupplications => 'ابحث في أدعية القرآن الكريم...';

  @override
  String get clearedEmptyAnswersSuccessfully => 'تم مسح الإجابات الفارغة بنجاح';

  @override
  String get tadbeerPauseSavedSuccessfully => 'تم حفظ وقفة التدبر بنجاح';

  @override
  String get reflectionAnswerHint => 'اكتب ما خطر ببالك...';

  @override
  String get doneAndSave => 'تم وحفظ';

  @override
  String get saveAndFinish => 'حفظ ما كتبت الآن وإنهاء';

  @override
  String get noMatchingBooks => 'لا توجد نتائج مطابقة لبحثك';

  @override
  String get booksSectionIsEmpty => 'هذا القسم فارغ حالياً';

  @override
  String get noSearchResultsHint =>
      'جرّب البحث بكلمة أخرى أو اختر تصنيفاً أو سلسلة أخرى.';

  @override
  String get emptySectionHint =>
      'لم تتم إضافة أي ملازم أو كتب في هذا القسم بعد.';

  @override
  String get sectionsTitle => 'الأقسام';

  @override
  String get myVersesSection => 'آياتي';

  @override
  String get toolsSection => 'الأدوات';

  @override
  String get appSection => 'التطبيق';

  @override
  String systemThemeLabel(String mode) {
    return 'تلقائي ($mode)';
  }

  @override
  String systemThemeExplanation(String mode) {
    return 'الوضع التلقائي: يتزامن مظهر التطبيق آلياً مع إعدادات هاتفك (المظهر المفعّل حالياً في جهازك: $mode).';
  }

  @override
  String exportNoteFailed(String error) {
    return 'تعذر تصدير الملاحظة: $error';
  }

  @override
  String noteWordCharCount(String words, String chars) {
    return '$words كلمة · $chars حرف';
  }

  @override
  String searchInSection(String section) {
    return 'ابحث في $section...';
  }

  @override
  String verseAddedToLink(String title) {
    return 'تمت إضافة الآية إلى رابط «$title»';
  }

  @override
  String reflectionNotesCount(String count) {
    return 'كروت الملاحظات والتدبرات ($count)';
  }

  @override
  String connectedVersesCount(String count) {
    return 'الآيات المرتبطة ($count)';
  }

  @override
  String deleteLinkConfirm(String title) {
    return 'هل أنت متأكد من رغبتك في حذف رابط «$title»؟';
  }

  @override
  String linkDeleted(String title) {
    return 'تم حذف رابط «$title»';
  }

  @override
  String itemCopied(String title) {
    return 'تم نسخ $title إلى الحافظة بنجاح';
  }

  @override
  String duaAlert(String text) {
    return 'تنبيه: $text';
  }

  @override
  String questionOfTotal(String number, String total) {
    return 'السؤال $number من $total';
  }

  @override
  String get permissionsTitle => 'أذونات التطبيق';

  @override
  String get permissionsBody =>
      'يحتاج تدبير إذن الإشعارات والمنبهات ليذكّرك بوردك وأذكارك في وقتها، ولو كان التطبيق مغلقاً. لا يُرسَل شيء خارج جهازك.';

  @override
  String get permissionsAllow => 'سماح';

  @override
  String get permissionsLater => 'لاحقاً';

  @override
  String get continuousRecitation => 'متابعة التلاوة (اضغط لآية واحدة)';

  @override
  String get singleAyahRecitation => 'آية واحدة (اضغط للمتابعة)';

  @override
  String get ayahFinished => 'انتهت الآية';

  @override
  String get myReflectionsCardHint => 'وقفات التدبر التي كتبتها';

  @override
  String get notesCardHint => 'خواطرك على الآيات';

  @override
  String get memorizationCardHint => 'احفظ وراجع في وقته';

  @override
  String get searchCardHint => 'في القرآن وكل ما حفظت';

  @override
  String get ayahLinksCardHint => 'اربط الآيات بموضوع واحد';

  @override
  String get guidedPathwaysCardHint => 'رحلات تدبر يومًا بيوم';

  @override
  String get booksAndBookletsCardHint => 'الملازم والكتب للقراءة';

  @override
  String get tourSkip => 'تخطٍّ';

  @override
  String get tourNext => 'التالي';

  @override
  String get tourStart => 'ابدأ رحلتك';

  @override
  String get tourGotIt => 'فهمت';

  @override
  String get guideButton => 'شرح هذا القسم';

  @override
  String get tour1Title => 'كتاب أنزلناه إليك مبارك ليدبروا آياته';

  @override
  String get tour1Body =>
      'اضغط مطوّلاً على أي آية لتتدبّرها، أو تحفظها، أو تستمع إليها، أو تربطها بغيرها.';

  @override
  String get tour2Title => 'من القراءة إلى التدبّر';

  @override
  String get tour2Body =>
      'أربعة أسئلة لكل آية تفتح لك معانيها، وروابط تجمع الآيات في موضوع واحد.';

  @override
  String get tour3Title => 'استمع بأصوات كبار القرّاء';

  @override
  String get tour3Body =>
      'تابع السورة أو قف عند آية واحدة، ونزّل التلاوة لتسمعها دون إنترنت.';

  @override
  String get tour4Title => 'وردك اليومي يمشي معك';

  @override
  String get tour4Body =>
      'ختمة بخطة، وسلسلة أيام، وتسبيح، وودجت يضع آية على شاشة هاتفك.';

  @override
  String get tour5Title => 'رفيقك في رحلتك مع القرآن';

  @override
  String get tour5Body =>
      'كل ما تحتاجه للقراءة والتدبّر والذكر في مكان واحد، ويعمل دون إنترنت.';

  @override
  String get tourSampleAnswer => 'أن الله معي في كل حال';

  @override
  String get tourSampleAnswer2 => 'مع العسر يسر، فلا أيأس';

  @override
  String get tourSampleAnswer3 => 'ذكر الله يُسكن قلبي';

  @override
  String get tourCreateLink => 'رابط جديد';

  @override
  String get tourSampleLink => 'أبواب الرزق';

  @override
  String get tourLinkNote1 => 'الباب الأول: التقوى';

  @override
  String get tourLinkNote2 => 'الباب الثاني: الاستغفار';

  @override
  String get tourLinkNote3 => 'الباب الثالث: الشكر';

  @override
  String get tourSamplePatienceLink => 'بشائر الصبر';

  @override
  String get tourPatienceNote1 => 'معية الله وتأييده لأهل الصبر';

  @override
  String get tourPatienceNote2 => 'جزاء الصابرين عظيم بلا حصر';

  @override
  String get tourSamplePathway => 'مسار الصبر';

  @override
  String get tourSamplePathwayHint => 'سبعة أيام، في كل يوم آية وسؤال';

  @override
  String get tourDayOne => 'اليوم الأول';

  @override
  String get tourSampleQuestion => 'متى استعنت بالصبر آخر مرة؟';

  @override
  String get tourSampleReciter => 'محمود خليل الحصري';

  @override
  String get tourStreak => 'يوم متتالٍ';

  @override
  String get guideQiblaTitle => 'اتجاه القبلة';

  @override
  String get guideQiblaBody =>
      'حدّد موقعك مرة، ثم أمسك الهاتف مستوياً وأدره حتى يشير السهم إلى الكعبة.';

  @override
  String get walkAyahTitle => 'آية للتدبّر';

  @override
  String get walkAyahBody =>
      'آيات تتجدّد كل يوم، اسحب بينها واضغط «تدبّرها» لتكتب وقفتك.';

  @override
  String get walkQuranTitle => 'مصحفك ورحلتك';

  @override
  String get walkQuranBody =>
      'تابع القراءة من حيث توقفت، ومن هنا تبدأ ختمتك وترى تقدّمك.';

  @override
  String get walkSearchTitle => 'ابحث في كل شيء';

  @override
  String get walkSearchBody =>
      'اكتب كلمة فتجد الآيات وملاحظاتك ووقفاتك في مكان واحد.';

  @override
  String get walkTabsTitle => 'تنقّل بين الأقسام';

  @override
  String get walkTabsBody =>
      'الرئيسية والمصحف والاستغفار والأدعية، بلمسة واحدة من أي مكان.';

  @override
  String get walkMoreTitle => 'المزيد';

  @override
  String get walkMoreBody =>
      'هنا روابط الآيات ومسارات التدبّر والحفظ والكتب وكل الأقسام.';

  @override
  String get walkTipTitle => 'نصيحة أخيرة';

  @override
  String get walkTipBody =>
      'إن لم تعرف ما يفعله زر، فاضغط عليه مطوّلاً ليظهر لك وصفه.';

  @override
  String get walkReplay => 'دليل الشاشة الرئيسية';

  @override
  String get walkReplayHint => 'أعد التعرّف على أهم ما في الرئيسية';

  @override
  String get fileSavedToDevice => 'تم الحفظ في الجهاز';

  @override
  String get sleepAdhkar => 'أذكار النوم';

  @override
  String get wakingAdhkar => 'أذكار الاستيقاظ';

  @override
  String get afterPrayerAdhkar => 'أذكار بعد الصلاة';

  @override
  String get mosqueAdhkar => 'أذكار المسجد';

  @override
  String get tourReplay => 'جولة في التطبيق';

  @override
  String get tourReplayHint => 'شاهد الجولة التعريفية من جديد';

  @override
  String get guideReflections1Title => 'ابدأ وقفتك من الآية';

  @override
  String get guideReflections1Body =>
      'اضغط مطوّلاً على أي آية في المصحف، ثم اختر «وقفة تدبر» من وسط القائمة.';

  @override
  String get guideReflections2Title => 'أربعة أسئلة تفتح المعنى';

  @override
  String get guideReflections2Body =>
      'أجب عمّا يحضرك ولو بكلمة: ما الذي توقّفت عنده، وماذا تقول لك الآية، وماذا حرّكت فيك، وما العمل الذي تدعوك إليه.';

  @override
  String get guideReflections3Title => 'وقفاتك محفوظة هنا';

  @override
  String get guideReflections3Body =>
      'تجد كل وقفة في «وقفاتي»، وتظهر زهرة التدبّر فوق رقم الآية في المصحف لتعود إليها.';

  @override
  String get guideLinks1Title => 'موضوع يجمع الآيات';

  @override
  String get guideLinks1Body =>
      'أنشئ رابطاً باسم موضوع تريد تدبّره، مثل أبواب الرزق أو الصبر أو الرحمة.';

  @override
  String get guideLinks2Title => 'آيات يجمعها معنى واحد';

  @override
  String get guideLinks2Body =>
      'أضف آيات الموضوع، واكتب عند كل آية ما فهمته منها.';

  @override
  String get guideLinks3Title => 'انظر الصورة كاملة';

  @override
  String get guideLinks3Body =>
      'اعرض الرابط شبكةً ترى فيها كيف تتكامل الآيات، أو قائمة تقرؤها بالترتيب.';

  @override
  String get guidePathways1Title => 'رحلة تدبّر يوماً بيوم';

  @override
  String get guidePathways1Body =>
      'اختر مساراً في موضوع، وفي كل يوم خطوة صغيرة واحدة لا تثقل عليك.';

  @override
  String get guidePathways2Title => 'آية اليوم وسؤالها';

  @override
  String get guidePathways2Body =>
      'اقرأ الآية بتمهّل، ثم أجب عن سؤال اليوم بما يحضرك.';

  @override
  String get guidePathways3Title => 'خطوة بعد خطوة';

  @override
  String get guidePathways3Body =>
      'كلما أتممت يوماً أُضيء الذي بعده، ويحفظ التطبيق موضعك لتكمل متى عدت.';

  @override
  String get guideMushafTitle => 'المصحف';

  @override
  String get guideMushafBody =>
      'اسحب لتقليب الصفحات، واضغط مطوّلاً على الآية لقائمتها. وتظهر علاماتك من حفظ وملاحظة وتدبّر فوق رقم الآية.';

  @override
  String get guideMemorizationTitle => 'الحفظ والمراجعة';

  @override
  String get guideMemorizationBody =>
      'أضف الآيات التي تحفظها، وراجع كل يوم ما حان وقته. ما تتقنه تتباعد مراجعته، وما تنساه يعود إليك قريباً.';

  @override
  String get guideNotesTitle => 'الملاحظات';

  @override
  String get guideNotesBody =>
      'اكتب خاطرتك على آية أو خاطرة عامة، وصدّرها PDF أو اجمعها في دفتر تدبّر.';

  @override
  String get guideSearchTitle => 'البحث';

  @override
  String get guideSearchBody => 'ابحث في القرآن وكل ما حفظته في 11 قسماً معاً.';

  @override
  String get guideBooksTitle => 'الكتب والملازم';

  @override
  String get guideBooksBody =>
      'اقرأ الملازم والكتب داخل التطبيق، وتابع من حيث توقفت.';

  @override
  String get guideDuasTitle => 'الأدعية';

  @override
  String get guideDuasBody =>
      'أدعية القرآن والسنة وأهل البيت، وأذكار يومية بعدّاد. انسخ الدعاء أو افتحه في المصحف.';

  @override
  String get guideTasbeehTitle => 'التسبيح والاستغفار';

  @override
  String get guideTasbeehBody =>
      'اضغط على الدائرة للعدّ، واختر الهدف ٣٣ أو ١٠٠، ويمكن أن يعدّ عنك تلقائياً وينتقل إلى الذكر التالي. يمكنك السحب خارج دائرة العدّ للتنقّل بين التبويبات.';

  @override
  String get guideJourneyTitle => 'رحلتي والختمة';

  @override
  String get guideJourneyBody =>
      'ابدأ الختمة واستكملها من رحلتي. يُحفظ مكانها مستقلًا عن التصفح، ويعيدك البحث إلى المصحف العادي. اضبط الورد وتوزيعه من إعدادات الختمة.';

  @override
  String get guideRemindersTitle => 'الإشعارات';

  @override
  String get guideRemindersBody =>
      'فعّل تذكيرًا جاهزًا أو أضف إشعارًا خاصًا بك. اضغط «جرّب التذكير الآن» لإرسال إشعار تجريبي.';

  @override
  String get guideBackupTitle => 'النسخ الاحتياطي';

  @override
  String get guideBackupBody =>
      'صدّر نسخة مشفّرة بكلمة سرّ من بياناتك واحفظها خارج الهاتف، لتستعيدها إن غيّرت جهازك.';

  @override
  String guideStep(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String widgetPortionLeft(String left, String portion) {
    return 'ورد اليوم: بقي $left من $portion صفحة';
  }

  @override
  String get linksReordered => 'تمت إعادة الترتيب تلقائيًا';

  @override
  String get pdfFileMissing => 'ملف الـ PDF غير موجود على الجهاز.';

  @override
  String get attachedFileMissing => 'الملف المرفق غير موجود على الجهاز.';

  @override
  String pdfReadFailed(String error) {
    return 'تعذر قراءة ملف الـ PDF: $error';
  }

  @override
  String fileReadFailed(String error) {
    return 'تعذر قراءة محتوى الملف: $error';
  }

  @override
  String pdfShowFailed(String error) {
    return 'خطأ أثناء عرض الملف: $error';
  }

  @override
  String pdfPageFailed(String page, String error) {
    return 'تعذر تحميل الصفحة $page: $error';
  }

  @override
  String booksCountLabel(String count) {
    return '$count كتاب/ملزمة';
  }

  @override
  String get mushafMenu => 'القائمة';

  @override
  String get previousPage => 'الصفحة السابقة';

  @override
  String get nextPage => 'الصفحة التالية';

  @override
  String get enterPageRange => 'أدخل رقم الصفحة بين ١ و ٦٠٤';

  @override
  String get doneLabel => 'تم';

  @override
  String get hideBar => 'إخفاء الشريط';

  @override
  String wordsCount(String count) {
    return '$count كلمات';
  }

  @override
  String get closePanel => 'إغلاق اللوحة';

  @override
  String get stopAlarm => 'إيقاف المنبه';

  @override
  String get testAlarmTitle => 'منبه تجريبي — تَدبِير';

  @override
  String get testNoticeTitle => 'إشعار تجريبي — تَدبِير';

  @override
  String get testAlarmBody =>
      'هذا تنبيه كالمنبه برنين مستمر — اضغط «إيقاف المنبه» أو «فتح المصحف»';

  @override
  String get testNoticeBody => 'نظام الإشعارات يعمل بنجاح في تطبيق تَدبِير';

  @override
  String get reminderDefaultTitle => 'ورد القرآن الكريم';

  @override
  String get scrollDown => 'مرّر للأسفل';

  @override
  String pageAbbrOfTotal(String page, String total) {
    return 'ص $page من $total';
  }

  @override
  String get tourTodayPortion => 'ورد اليوم';

  @override
  String get tourPagesToday => '٤ من ٥ صفحات';

  @override
  String get tourSampleNote => 'التقوى تفتح أبواباً لا أراها';

  @override
  String get tourRemembered => 'تذكّرت';

  @override
  String get tourForgot => 'نسيت';

  @override
  String get tourNextReview => 'المراجعة بعد ٣ أيام';

  @override
  String get tourBookSample => 'هدي القرآن';

  @override
  String get dhikrSubhanAllah => 'سبحان الله';

  @override
  String get tourDuaQuran => 'القرآن';

  @override
  String get tourDuaSunnah => 'السنة';

  @override
  String get tourDuaAdhkar => 'الأذكار';

  @override
  String get startupFailed =>
      'تعذّر فتح التطبيق. أعد تشغيله، وإن تكرر هذا فأخبرنا بالخطأ أدناه.';

  @override
  String get restoreWrongPassword => 'كلمة المرور غير صحيحة، أو الملف تالف.';

  @override
  String get restoreNewerVersion =>
      'هذه النسخة من إصدار أحدث من التطبيق. حدّث التطبيق ثم أعد المحاولة.';

  @override
  String get snoozeAction => 'بعد 10 دقائق';

  @override
  String get markReadAction => 'قرأت';

  @override
  String get notificationsOffNotice => 'الإشعارات متوقفة، فلن تصلك التذكيرات.';

  @override
  String get exactAlarmsOffNotice =>
      'المنبهات الدقيقة غير مسموحة، فقد تتأخر التذكيرات عن وقتها.';

  @override
  String get enablePermission => 'تفعيل';

  @override
  String get batteryHintNotice =>
      'هاتفك قد يوقف التذكيرات لتوفير البطارية. من إعدادات التطبيق اجعل البطارية «بلا قيود».';

  @override
  String get openSettings => 'الإعدادات';

  @override
  String get digitalKhattAttribution =>
      'خط Digital Khatt من مشروع DigitalKhatt وTarteel، بترخيص SIL OFL 1.1.';

  @override
  String get cardColor => 'لون البطاقة';

  @override
  String get cardColorDefault => 'افتراضي';

  @override
  String get cardColorDark => 'داكن';

  @override
  String cardColorHighlight(String n) {
    return 'تمييز $n';
  }

  @override
  String get threadModeOn => 'مدّ خيط بين بطاقتين';

  @override
  String get threadModeOff => 'إنهاء مدّ الخيوط';

  @override
  String get threadPickFirst => 'اختر البطاقة الأولى';

  @override
  String get threadPickSecond =>
      'اختر البطاقة الثانية، أو زوجاً موصولاً لقطع خيطه';

  @override
  String get hideHubLines => 'إخفاء الخطوط التلقائية';

  @override
  String get showHubLines => 'إظهار الخطوط التلقائية';

  @override
  String get hideThreads => 'إخفاء الخيوط اليدوية';

  @override
  String get showThreads => 'إظهار الخيوط اليدوية';

  @override
  String get downloadingUpdate => 'جارٍ تنزيل التحديث...';

  @override
  String get viewAction => 'عرض';

  @override
  String get updateDownloadedReadyToInstall => 'اكتمل التنزيل! جاهز للتثبيت';

  @override
  String get installAction => 'تثبيت';

  @override
  String get repeatAndPlaybackOptions => 'تكرار الآية ونمط التلاوة';

  @override
  String get modeContinuous => 'نمط التلاوة: مستمر';

  @override
  String get modeSingleAyah => 'نمط التلاوة: آية واحدة';

  @override
  String get switchToSingleMode => '(تبديل لفردي)';

  @override
  String get switchToContinuousMode => '(تبديل لمستمر)';

  @override
  String get noRepeat1x => 'بدون تكرار (مرة واحدة)';

  @override
  String get addAsSeparateCards => 'إضافتها كبطاقات منفصلة';

  @override
  String get addToLinkAgain => 'إضافة إلى الرابط مجدداً';

  @override
  String get rangeFromLabel => 'من:';

  @override
  String get rangeToLabel => 'إلى:';

  @override
  String get deselect => 'إلغاء التحديد';

  @override
  String get moveUp => 'تقديم للأعلى';

  @override
  String get moveDown => 'تأخير للأسفل';

  @override
  String get duplicateVerseCard => 'تكرار كرت الآية';

  @override
  String get verseCardDuplicated => 'تم تكرار كرت الآية بنجاح';

  @override
  String get duplicateCard => 'تكرار البطاقة';

  @override
  String get cardDuplicated => 'تم تكرار البطاقة بنجاح';

  @override
  String get noteCardDuplicatedInLink => 'تم تكرار بطاقة الخاطرة في الرابط';

  @override
  String get verseCardDuplicatedInLink => 'تم تكرار كرت الآية في الرابط';

  @override
  String get duplicateVerseCardShort => 'تكرار كرت الآية';

  @override
  String get linkReflectionNoteHint =>
      'خاطرة حول الآية / الآيات في هذا الرابط (اختياري)...';

  @override
  String get feedbackSuggestions => 'الآراء والمقترحات';

  @override
  String get newDuplicatedNoteCreatedSuccessfully =>
      'تم إنشاء نسخة مكررة جديدة بنجاح';

  @override
  String get duplicateAsNewNote => 'تكرار كخاطرة جديدة';

  @override
  String get noteDuplicatedSuccessfully => 'تم تكرار الملاحظة بنجاح';

  @override
  String get failedToDuplicateNote => 'تعذر تكرار الملاحظة';

  @override
  String get duplicateNoteAction => 'تكرار الملاحظة';

  @override
  String get locationUpdatedSuccessfully => 'تم تحديث موقعك الحالي بنجاح';

  @override
  String get aboutTadbeerSources => 'عن تَدبِير والمصادر المعتمدة';

  @override
  String get missionMethodologyCredits => 'الرسالة، والمنهج، ومصادر التوثيق';

  @override
  String get missionMethodologySources => 'نبذة عن المنهج والمصادر والتوثيق';

  @override
  String get strictOfflinePrivacyZeroDataCollection =>
      'خصوصية تامة محلياً دون جمع أي بيانات';

  @override
  String get updatesCommunity => 'التحديثات والمجتمع';

  @override
  String get updateReadyToInstall => 'التحديث جاهز للتثبيت';

  @override
  String get checkForUpdates => 'التحقق من التحديثات';

  @override
  String get autoCheckOnLaunch => 'التحقق التلقائي عند فتح التطبيق';

  @override
  String get notifyOnNewVersion => 'إشعارك عند توفر إصدار رسمي جديد';

  @override
  String get telegramChannel => 'قناة تيليجرام';

  @override
  String get sendFeedback => 'إرسال رأي أو اقتراح';

  @override
  String get newUpdateAvailable => 'يتوفر تحديث جديد';

  @override
  String get whatsNewInRelease => 'ما الجديد في هذا الإصدار:';

  @override
  String get generalPerformanceAndUiImprovements =>
      'تحسينات عامة في الأداء والواجهة.';

  @override
  String get downloadingAndPreparingInstall =>
      'جارٍ التحميل والتثبيت التلقائي...';

  @override
  String get cancelUpdateDownload => 'إلغاء التحميل';

  @override
  String get downloadCompleteTapInstall =>
      'اكتمل التحميل! اضغط على التثبيت لتحديث التطبيق.';

  @override
  String get installUpdateNow => 'تثبيت التحديث الآن';

  @override
  String get reDownload => 'إعادة التنزيل';

  @override
  String get autoDownloadFailed =>
      'تعذر إكمال التحميل التلقائي. يمكنك إعادة المحاولة أو التحميل عبر تيليجرام.';

  @override
  String get retryDownload => 'إعادة المحاولة';

  @override
  String get telegramLabel => 'تيليجرام';

  @override
  String get downloadInstallUpdate => 'تحميل وتثبيت التحديث تلقائياً';

  @override
  String get downloadViaOfficialTelegram => 'تحميل عبر قناة تيليجرام الرسمية';

  @override
  String get checkingForUpdates => 'جارٍ التحقق من وجود تحديثات...';

  @override
  String get updateCheckFailed =>
      'تعذر التحقق من التحديثات، يرجى التأكد من اتصالك بالإنترنت.';

  @override
  String appVersionTagline(String version) {
    return 'الإصدار $version · مجاني وبدون إعلانات، ويعمل دون إنترنت';
  }

  @override
  String downloadingUpdatePercent(Object percent) {
    return 'جارٍ تحميل التحديث ($percent%)';
  }

  @override
  String ayahRangeReference(String surahName, String fromAyah, String toAyah) {
    return '$surahName [الآيات $fromAyah - $toAyah]';
  }

  @override
  String mergeVersesInOneCard(Object count) {
    return 'دمج ($count) آيات في كرت واحد';
  }

  @override
  String addSelectedVerses(Object count) {
    return 'إضافة ($count) آيات محددة';
  }

  @override
  String includePreviousAyah(String ayah) {
    return 'ضم الآية السابقة ($ayah)';
  }

  @override
  String includePreviousAyahShort(String ayah) {
    return 'ضم الآية السابقة ($ayah)';
  }

  @override
  String includeNextAyah(String ayah) {
    return 'ضم الآية اللاحقة ($ayah)';
  }

  @override
  String includeNextAyahShort(String ayah) {
    return 'ضم الآية اللاحقة ($ayah)';
  }

  @override
  String excludeAyah(String ayah) {
    return 'استبعاد ($ayah)';
  }

  @override
  String selectPreviousAyahOnly(String ayah) {
    return 'اختيار الآية السابقة فقط ($ayah)';
  }

  @override
  String multiSelectedCount(Object count) {
    return 'تحديد متعدد ($count)';
  }

  @override
  String addToExistingLinkCount(Object count) {
    return 'إضافة إلى رابط موجود ($count):';
  }

  @override
  String repeatAyahTimes(String times) {
    return 'تكرار الآية ×$times مرات';
  }

  @override
  String usingLatestVersion(String version) {
    return 'أنت تستخدم أحدث إصدار من تطبيق تدبير (v$version)';
  }

  @override
  String linkedVersesCount(String count) {
    return '$count آيات مرتبطة';
  }

  @override
  String duaVersesLabel(String ayahs) {
    return 'الآيات $ayahs';
  }

  @override
  String duaVerseLabel(String ayah) {
    return 'الآية $ayah';
  }

  @override
  String get copyLabel => 'نسخة';

  @override
  String searchRootSection(String section, String root) {
    return '$section (جذر: $root)';
  }

  @override
  String rootLabel(String root) {
    return 'جذر: $root';
  }

  @override
  String noteAyahTitle(String surahName, String ayahNumber) {
    return 'تدبر سورة $surahName · آية $ayahNumber';
  }

  @override
  String get tadbeerPauseRecorded => 'وقفة تدبرية مسجلة';

  @override
  String tadbeerPauseReference(String surahName, String ayahNumber) {
    return 'وقفة تدبر: سورة $surahName · الآية $ayahNumber';
  }

  @override
  String duaTitleReference(String title, String surahName, String ayahs) {
    return '$title · سورة $surahName ($ayahs)';
  }

  @override
  String duaFromSurah(String surahName, String ayahs) {
    return 'دعاء من سورة $surahName · الآية $ayahs';
  }

  @override
  String get daily => 'يومي';

  @override
  String reminderTimeAt(String time) {
    return 'وقت التنبيه: $time';
  }

  @override
  String bookAuthor(String author) {
    return 'المؤلف: $author';
  }

  @override
  String get pdfBooklet => 'ملزمة PDF';

  @override
  String get textBook => 'كتاب نصي';

  @override
  String get highlightRemoved => 'أُزيل التظليل';

  @override
  String get addToHifz => 'أضف للحفظ';

  @override
  String get inHifzProgress => 'قيد الحفظ';

  @override
  String versesInProgress(String n) {
    return 'قيد الحفظ: $n';
  }

  @override
  String inProgressShort(String n) {
    return 'قيد الحفظ $n';
  }

  @override
  String get surahAllVerses => 'كل آيات السورة';

  @override
  String surahTrackedVerses(String n) {
    return 'الآيات المضافة للحفظ ($n)';
  }

  @override
  String surahDueVerses(String n) {
    return 'المستحقة اليوم في السورة ($n)';
  }

  @override
  String get customAyahRange => 'تحديد نطاق آيات';

  @override
  String get startSession => 'بدء الجلسة';

  @override
  String continueFromAyah(String n) {
    return 'المتابعة من الآية $n';
  }

  @override
  String get revealNextWord => 'كلمة إضافية';

  @override
  String get removeFromHifz => 'إزالة من الحفظ';

  @override
  String sessionSummaryAllMastered(String n) {
    return 'أتقنت جميع الآيات ($n)! بارك الله فيك.';
  }

  @override
  String moreWordsCount(String n) {
    return '+$n كلمات';
  }

  @override
  String get restartPathway => 'إعادة المسار';

  @override
  String get inProgressFilter => 'قيد التقدم';

  @override
  String get completedFilter => 'مكتمل';

  @override
  String get myReflectionLabel => 'وقفتي';
}
