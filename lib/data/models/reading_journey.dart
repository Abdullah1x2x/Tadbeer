/// رحلة القراءة: خطة الختمة وسجل الصفحات المقروءة يومياً.
///
/// سجل محلي لما قرأه القارئ: الصفحات المقروءة كل يوم (للورد والرسم الأسبوعي)،
/// وأيام النشاط (للسلسلة)، وخطة ختمة اختيارية.
library;

import 'dart:math' as math;

/// عدد صفحات مصحف المدينة.
const int mushafPageCount = 604;

/// مفتاح ثابت لليوم (yyyy-MM-dd) بالتوقيت المحلي.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// الصفحة التالية، مع الالتفاف من ٦٠٤ إلى ١.
int nextMushafPage(int page) => page % mushafPageCount + 1;

/// تُحفظ أول صفحة ناقصة والصفحات المنجزة بعدها دون احتساب الفجوات.
class KhatmaPlan {
  /// تاريخ البدء (أول اليوم).
  final DateTime startDate;

  final int days;

  final int startPage;

  /// أول صفحة لم تُقرأ، وقد تختلف عن موضع التوقف.
  final int currentPage;

  /// الصفحات المنجزة.
  final int advanced;

  /// آخر يوم تقدمت فيه الختمة أو رجعت (yyyy-MM-dd)، و[advanced] أول ذلك اليوم:
  /// ورد اليوم هو ما تقدمته الختمة منذئذ، فيتفق مع حلقة التقدم وموضع القراءة.
  final String? day;
  final int advancedAtDayStart;

  final bool catchUp;
  final List<int> weights;
  final bool prayerAlerts;
  final Set<String> readingDays;
  final int seconds;
  final Set<int> ahead;

  bool hasRead(int page) =>
      page >= startPage && (page < currentPage || ahead.contains(page));

  int target(DateTime now) {
    final left = totalPages - advanced + advancedOn(now);
    final remainingDays = days - dayNumber(now) + 1;
    return math.max(
      1,
      catchUp ? (left / remainingDays).ceil() : math.min(left, pagesPerDay),
    );
  }

  List<int> portions(DateTime now) {
    if (weights.length != 5) return const [];
    final sum = weights.reduce((a, b) => a + b);
    if (sum <= 0) return const [];
    final result = [for (final w in weights) target(now) * w ~/ sum];
    final order = [0, 1, 2, 3, 4]
      ..sort(
        (a, b) => (target(now) * weights[b] % sum).compareTo(
          target(now) * weights[a] % sum,
        ),
      );
    final rest = target(now) - result.reduce((a, b) => a + b);
    for (var i = 0; i < rest; i++) {
      result[order[i]]++;
    }
    return result;
  }

  KhatmaPlan({
    this.catchUp = false,
    this.weights = const [],
    this.prayerAlerts = false,
    this.readingDays = const {},
    this.seconds = 0,
    this.ahead = const {},
    required DateTime startDate,
    required int days,
    int startPage = 1,
    int? currentPage,
    int advanced = 0,
    String? day,
    this.advancedAtDayStart = 0,
  }) : days = days.clamp(1, 3650),
       startPage = startPage.clamp(1, mushafPageCount),
       startDate = DateTime(startDate.year, startDate.month, startDate.day),
       currentPage = (currentPage ?? startPage).clamp(1, mushafPageCount),
       advanced = advanced < 0 ? 0 : advanced,
       day = day ?? dayKey(startDate);

  /// صفحات الختمة: من صفحة البدء إلى آخر المصحف.
  int get totalPages => mushafPageCount - startPage + 1;

  /// الورد اليومي بالصفحات.
  int get pagesPerDay => (totalPages / days).ceil();

  /// نسبة الإنجاز من ٠ إلى ١.
  double get progress => (advanced / totalPages).clamp(0.0, 1.0);

  /// تكتمل الختمة بقراءة آخر صفحة في المصحف.
  bool get isComplete => advanced >= totalPages;

  /// رقم اليوم في الخطة (من ١)، محصوراً بين ١ وعدد الأيام.
  int dayNumber(DateTime now) {
    // بـ UTC، فلا ينقص يوم عند بدء التوقيت الصيفي.
    final today = DateTime.utc(now.year, now.month, now.day);
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    return (today.difference(start).inDays + 1).clamp(1, days);
  }

  /// الصفحات المفترض إنجازها قبل اليوم؛ ورد اليوم لا يُعدّ تأخراً حتى ينتهي
  /// اليوم.
  int expectedPagesBefore(DateTime now) =>
      (pagesPerDay * (dayNumber(now) - 1)).clamp(0, totalPages);

  /// ما فات من ورد الأيام السابقة في [now]. لا تُنقصه قراءة ورد اليوم، بل ما
  /// زاد عليه.
  int missed(DateTime now) {
    final today = advancedOn(now);
    final extra = math.max(0, today - target(now));
    return math.max(0, expectedPagesBefore(now) - (advanced - today) - extra);
  }

  /// هل تكفي قراءة ورد اليوم كل يوم للختم في الموعد.
  bool onTime(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final end = DateTime.utc(
      startDate.year,
      startDate.month,
      startDate.day + days,
    );
    final left = totalPages - advanced + advancedOn(now);
    return target(now) * end.difference(today).inDays >= left;
  }

  /// صفحات تقدمتها الختمة في [now].
  int advancedOn(DateTime now) =>
      day == dayKey(now) ? math.max(0, advanced - advancedAtDayStart) : 0;

  /// إذا سُدّت فجوة يتجاوز المؤشر الصفحات التي سبق إنجازها.
  KhatmaPlan read(int page, DateTime now, {int elapsed = 0}) {
    if (page < startPage || page > mushafPageCount || hasRead(page)) {
      return this;
    }
    final pending = {...ahead, page};
    var first = currentPage;
    while (pending.remove(first)) {
      first++;
    }
    return _copy(
      now,
      currentPage: first,
      advanced: advanced + 1,
      pending: pending,
      elapsed: elapsed,
    );
  }

  /// ينقل الختمة يدوياً في [now] إلى [page]، ويُحسب ما قبلها منجزاً؛ والرجوع
  /// قبل صفحة البدء يجعلها البداية.
  KhatmaPlan moveTo(int page, DateTime now) {
    final start = page < startPage ? page : startPage;
    return _copy(
      now,
      currentPage: page,
      advanced: page - start,
      startPage: start,
    );
  }

  KhatmaPlan _copy(
    DateTime now, {
    required int currentPage,
    required int advanced,
    int? startPage,
    Set<int> pending = const {},
    int? elapsed,
  }) {
    final today = dayKey(now);
    return KhatmaPlan(
      startDate: startDate,
      days: days,
      catchUp: catchUp,
      weights: weights,
      prayerAlerts: prayerAlerts,
      readingDays: elapsed == null ? readingDays : {...readingDays, today},
      seconds: seconds + (elapsed ?? 0),
      ahead: pending,
      startPage: startPage ?? this.startPage,
      currentPage: currentPage,
      advanced: advanced,
      day: today,
      // أول تغيير في يوم جديد يبدأ ورده من حيث كانت الختمة.
      advancedAtDayStart: day == today ? advancedAtDayStart : this.advanced,
    );
  }

  Map<String, dynamic> toJson() => {
    'catchUp': catchUp,
    'weights': weights,
    'alerts': prayerAlerts,
    'readingDays': readingDays.toList(),
    'seconds': seconds,
    'ahead': ahead.toList(),
    'startDate': dayKey(startDate),
    'days': days,
    'startPage': startPage,
    'currentPage': currentPage,
    'advanced': advanced,
    'day': day,
    'advancedAtDayStart': advancedAtDayStart,
  };

  factory KhatmaPlan.fromJson(Map<String, dynamic> json) {
    final startDate = DateTime.parse(json['startDate'] as String);
    final days = (json['days'] as num).toInt();
    if (json['currentPage'] != null) {
      return KhatmaPlan(
        startDate: startDate,
        days: days,
        startPage: (json['startPage'] as num?)?.toInt() ?? 1,
        catchUp: json['catchUp'] == true,
        prayerAlerts: json['alerts'] == true,
        weights: (json['weights'] as List? ?? [])
            .whereType<int>()
            .map((v) => v.clamp(0, 1000))
            .toList(),
        readingDays: (json['readingDays'] as List? ?? [])
            .whereType<String>()
            .toSet(),
        seconds: json['seconds'] as int? ?? 0,
        ahead: (json['ahead'] as List? ?? []).whereType<int>().toSet(),
        currentPage: (json['currentPage'] as num).toInt(),
        advanced: (json['advanced'] as num?)?.toInt() ?? 0,
        // الحفظ الأقدم بلا يوم: يبدأ ورد اليوم من موضع الختمة الآن.
        day: json['day'] as String? ?? '',
        advancedAtDayStart: (json['advancedAtDayStart'] as num?)?.toInt() ?? 0,
      );
    }
    // صيغة قديمة: صفحات متفرقة وآخر صفحة مقروءة. نكمل بعد آخر صفحة، ونحفظ عدد
    // المنجز.
    final pages = (json['readPages'] as List? ?? const []).length;
    final last = (json['lastPage'] as num?)?.toInt();
    final clampedLast = last?.clamp(1, mushafPageCount);
    final current = clampedLast == null
        ? 1
        : (clampedLast >= mushafPageCount
              ? mushafPageCount
              : nextMushafPage(clampedLast));
    // الختمة قد تبدأ قرب آخر المصحف وتكمل من أوله، فالبداية تلتف كذلك.
    final startPage = clampedLast == null
        ? 1
        : (clampedLast - pages) % mushafPageCount + 1;
    return KhatmaPlan(
      startDate: startDate,
      days: days,
      startPage: startPage,
      currentPage: current,
      advanced: pages,
    );
  }
}

/// سجل رحلة القراءة كاملاً.
class ReadingJourney {
  final KhatmaPlan? plan;

  /// الصفحات المقروءة في كل يوم، بمفتاح [dayKey].
  final Map<String, Set<int>> dailyPages;

  /// أيام فيها تدبر أو حفظ؛ تُحسب في السلسلة مع أيام القراءة.
  final Set<String> activeDays;

  final List<Map<String, dynamic>> history;
  final int completedKhatmas;

  const ReadingJourney({
    this.plan,
    this.dailyPages = const {},
    this.activeDays = const {},
    this.history = const [],
    this.completedKhatmas = 0,
  });

  int pagesOn(DateTime day) => dailyPages[dayKey(day)]?.length ?? 0;

  /// ورد [day]: ما تقدمته الختمة فيه، أو الصفحات المقروءة إن لم تكن ختمة.
  int portionPagesOn(DateTime day) => plan?.advancedOn(day) ?? pagesOn(day);

  /// هل كان في [day] قراءة أو تدبر أو حفظ.
  bool isActiveOn(DateTime day) =>
      pagesOn(day) > 0 || activeDays.contains(dayKey(day));

  /// عدد الأيام المتتالية التي فيها نشاط حتى اليوم، أو حتى أمس إن لم يكن نشاط
  /// اليوم بعد، فلا تنقطع صباحاً.
  ///
  /// يرجع بأيام التقويم لا بـ 24 ساعة، فلا يُسقط تغيير التوقيت الصيفي يوماً.
  int streak(DateTime now) {
    var day = DateTime(now.year, now.month, now.day);
    if (!isActiveOn(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (isActiveOn(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  /// السلسلة قائمة لكن اليوم بلا نشاط بعد، فتنقطع عند منتصف الليل إن لم يقرأ
  /// القارئ أو يتدبر أو يحفظ.
  bool streakAtRisk(DateTime now) => !isActiveOn(now) && streak(now) > 0;

  /// صفحات آخر سبعة أيام، من الأقدم إلى اليوم.
  List<int> lastSevenDays(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (var i = 6; i >= 0; i--)
        pagesOn(DateTime(today.year, today.month, today.day - i)),
    ];
  }

  int get totalPages =>
      dailyPages.values.fold(0, (sum, pages) => sum + pages.length);

  /// يسجّل [page] مقروءة في [now] ويقدّم الختمة إن كانت صفحتها، وإتمام الختمة
  /// يمسح الخطة.
  ReadingJourney recordPage(
    int page,
    DateTime now, {
    bool khatma = true,
    int elapsed = 0,
  }) {
    final key = dayKey(now);
    return _withPlan(
      khatma ? plan?.read(page, now, elapsed: elapsed) : plan,
      now,
      dailyPages: {
        ...dailyPages,
        key: {...?dailyPages[key], page},
      },
    );
  }

  /// يسجّل يوماً فيه تدبر أو حفظ.
  ReadingJourney markActive(DateTime now) {
    final key = dayKey(now);
    if (activeDays.contains(key)) return this;
    return _copy(activeDays: {...activeDays, key});
  }

  /// يقرأ ما بقي من ورد اليوم دفعة واحدة: يتقدم المؤشر بالصفحات الباقية منه.
  ReadingJourney completePortion(DateTime now) {
    final p = plan;
    if (p == null) return this;
    var journey = this;
    var page = p.currentPage;
    final left = p.target(now) - portionPagesOn(now);
    for (var i = 0; i < left && journey.plan != null; i++) {
      journey = journey.recordPage(page, now);
      page = journey.plan?.currentPage ?? page;
    }
    return journey;
  }

  ReadingJourney moveKhatmaTo(int page, DateTime now) => plan == null
      ? this
      : _copy(plan: plan!.moveTo(page.clamp(1, mushafPageCount), now));

  ReadingJourney configure({
    required bool catchUp,
    required List<int> weights,
    required bool alerts,
  }) => plan == null
      ? this
      : _copy(
          plan: KhatmaPlan.fromJson({
            ...plan!.toJson(),
            'catchUp': catchUp,
            'weights': weights,
            'alerts': alerts,
          }),
        );

  /// يبدأ خطة ختمة من [startPage]، أو يستبدل الحالية.
  ReadingJourney startPlan(int days, DateTime now, {int startPage = 1}) =>
      _copy(
        plan: KhatmaPlan(
          startDate: now,
          days: days,
          startPage: startPage,
          // الفائت يتوزع على الأيام الباقية ما لم يغيّره القارئ.
          catchUp: true,
        ),
      );

  /// يلغي الخطة، ويبقى سجل القراءة.
  ReadingJourney cancelPlan() => ReadingJourney(
    dailyPages: dailyPages,
    activeDays: activeDays,
    history: history,
    completedKhatmas: completedKhatmas,
  );

  ReadingJourney _withPlan(
    KhatmaPlan? newPlan,
    DateTime now, {
    required Map<String, Set<int>> dailyPages,
  }) {
    var logs = history;
    var completed = completedKhatmas;
    if (newPlan != null && newPlan.isComplete) {
      logs = [
        {
          'start': dayKey(newPlan.startDate),
          'end': dayKey(now),
          'days': newPlan.readingDays.length,
          'seconds': newPlan.seconds,
          'pages': newPlan.totalPages,
        },
        ...history,
      ];
      completed++;
      newPlan = null;
    }
    return ReadingJourney(
      plan: newPlan,
      dailyPages: dailyPages,
      activeDays: activeDays,
      history: logs,
      completedKhatmas: completed,
    );
  }

  ReadingJourney _copy({KhatmaPlan? plan, Set<String>? activeDays}) =>
      ReadingJourney(
        plan: plan ?? this.plan,
        dailyPages: dailyPages,
        activeDays: activeDays ?? this.activeDays,
        history: history,
        completedKhatmas: completedKhatmas,
      );

  Map<String, dynamic> toJson() => {
    if (plan != null) 'plan': plan!.toJson(),
    'dailyPages': {
      for (final e in dailyPages.entries) e.key: (e.value.toList()..sort()),
    },
    'activeDays': (activeDays.toList()..sort()),
    'history': history,
    'completedKhatmas': completedKhatmas,
  };

  factory ReadingJourney.fromJson(Map<String, dynamic> json) => ReadingJourney(
    plan: json['plan'] is Map
        ? KhatmaPlan.fromJson(Map<String, dynamic>.from(json['plan'] as Map))
        : null,
    dailyPages: {
      for (final e in (json['dailyPages'] as Map? ?? const {}).entries)
        e.key as String: {for (final p in e.value as List) (p as num).toInt()},
    },
    activeDays: {
      for (final d in (json['activeDays'] as List? ?? const [])) d as String,
    },
    history: [
      for (final row in (json['history'] as List? ?? []).whereType<Map>())
        Map<String, dynamic>.from(row),
    ],
    completedKhatmas: (json['completedKhatmas'] as num?)?.toInt() ?? 0,
  );
}
