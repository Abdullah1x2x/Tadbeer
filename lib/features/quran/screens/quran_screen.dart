import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../../../app/localization.dart';
import '../../../app/main_shell.dart';
import '../../../core/theme/theme.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/motion/app_motion.dart';
import '../../search/ayah_match.dart';
import '../../../data/models/reading_journey.dart';
import '../../../data/storage/user_data_store.dart';
import '../../../core/utils/arabic_search_normalizer.dart';
import '../../../data/quran/quran_models.dart';
import '../../../data/quran/quran_repository.dart';
import '../widgets/ayah_rosette.dart';
import '../widgets/text_scale_control.dart';
import '../../audio/audio_bar.dart';
import '../../audio/listen_choice.dart';
import '../../audio/quran_audio.dart';
import '../../focus/focus_mode_screen.dart';
import '../../search/search_screen.dart';
import 'quran_page_view.dart';
import '../qcf/qcf_layout.dart';
import '../qcf/qcf_page_body.dart';
import '../widgets/quran_side_menu.dart';
import '../../../data/models/user_settings_model.dart';
import '../../../core/design_system/app_icons.dart';
import '../../onboarding/tour/section_guide.dart';

part 'quran_screen_dialogs.dart';

/// شاشة المصحف (٦٠٤ صفحات) بأدوات التدبر والبحث والتنقل والتلاوة.
class QuranScreen extends StatefulWidget {
  final bool khatma;
  final int? initialPage;
  final int? targetSurahNumber;
  final int? targetAyahNumber;
  final String? searchQuery;

  /// حين يُعرض المصحف تبويباً، يعكس هنا ظهور أدواته ليخفي الهيكل الشريط السفلي
  /// أثناء القراءة؛ وnull حين يُفتح صفحة مستقلة.
  final ValueNotifier<bool>? controlsVisible;

  const QuranScreen({
    super.key,
    this.khatma = false,
    this.initialPage,
    this.targetSurahNumber,
    this.targetAyahNumber,
    this.searchQuery,
    this.controlsVisible,
  });

  /// ساعة حساب وقت القراءة، تُستبدل في الاختبارات.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  static Future<void> openKhatma(NavigatorState navigator) async {
    final store = UserDataStore.instance;
    if (store.journey.plan == null) return;
    await navigator.push(
      MaterialPageRoute<void>(builder: (_) => const QuranScreen(khatma: true)),
    );
    // يُعلم المستمعين، فتعرض الرئيسية والرحلة الموضع الجديد.
    await store.saveFeatureState('khatma_reader', {
      ...store.featureState('khatma_reader'),
      'active': false,
    });
  }

  @override
  State<QuranScreen> createState() => _QuranScreenState();

  /// هل تتسع [size] لصفحتين متقابلتين: شاشة لوحية أو نافذة حاسوب، لا هاتف
  /// (أقصر أضلاعه دون ٦٠٠)، عرضها ٧٠٠ فأكثر، وتزيد على طولها بما تظهر به كل
  /// صفحة بقدر الصفحة الواحدة تقريباً (صفحة المدينة أطول من عرضها نحو ١٫٦٥ مرة).
  static bool showsSpread(Size size) =>
      size.width >= 700 &&
      size.shortestSide >= 600 &&
      size.width >= size.height * 1.2;
}

class _QuranScreenState extends State<QuranScreen> with WidgetsBindingObserver {
  late bool _khatma;
  bool _foreground = true;
  bool _drawer = false;
  bool get _visible => _foreground && _tickerEnabled && !_drawer;
  double _initialOffset = 0;
  int _restorePage = 0;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _bankTime();
    _foreground = state == AppLifecycleState.resumed;
    _checkDay();
    _watchDay();
    _startAutoCount();
    _settleLater();
  }

  void _leaveKhatma({bool restore = false}) {
    if (!_khatma) return;
    final store = UserDataStore.instance;
    unawaited(store.saveReader(true, {'active': false}));
    _clearGap();
    _settleTimer?.cancel();
    _dayTimer?.cancel();
    setState(() {
      _khatma = false;
      _pager = null;
    });
    // وقت الصفحة في الختمة لا يُحسب للمصحف العادي.
    _timeOnPage.clear();
    _pageShownAt = QuranScreen.now();
    _startAutoCount();
    if (restore) {
      final pos = store.readingPosition;
      _restorePage = pos.page;
      _initialOffset = _offset(false, pos.page);
      _jumpToPageIndex(
        pos.page - 1,
        selectedAyah: store.featureState('normal_reader')['selected'] == true
            ? QuranRepository.instance.getAyah(pos.surahNumber, pos.ayahNumber)
            : null,
        restore: true,
      );
    }
  }

  /// قارئ تبويب المصحف، ليستلم القراءة عند مغادرة شاشة الختمة.
  static _QuranScreenState? _tabReader;

  /// يغلق ما فوق الهيكل ويعرض تبويب المصحف وأدواته، ويميّز [ayah] إن وُجدت.
  static bool _showTab([Ayah? ayah, AyahMatch? match]) {
    if (!MainShell.isMounted ||
        MainShell.showFromOutside(ShellTab.quran) == null) {
      return false;
    }
    // إن لم يُبنَ التبويب بعد، فسيقرأ الموضع المحفوظ عند بنائه.
    if (_tabReader == null && match != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _tabReader?._receive(ayah, match);
      });
    } else {
      _tabReader?._receive(ayah, match);
    }
    return true;
  }

  void _receive(Ayah? ayah, AyahMatch? match) {
    if (!mounted) return;
    setState(() {
      _searchMatch = match;
      _showTopBar = true;
      if (ayah != null) {
        _initialOffset = 0;
        _activeSelectedAyah = ayah;
      }
    });
    widget.controlsVisible?.value = true;
  }

  /// يغادر شاشة الختمة إلى تبويب المصحف، على [page] أو على موضعه المحفوظ.
  /// يعيد false خارج الهيكل، فيكمل القارئ في مكانه.
  bool _returnToTab({int? page, Ayah? ayah}) {
    if (!widget.khatma || !MainShell.isMounted) return false;
    if (page != null) _saveNormalPosition(page, selected: ayah, active: false);
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    return _showTab(ayah, ayah?.id == _searchMatch?.id ? _searchMatch : null);
  }

  /// تنبيه لا يقاطع القراءة، ومعه زر العودة إلى المصحف العادي.
  void _showKhatmaNotice(String text, {bool canLeave = true}) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 10),
        persist: false,
        action: !canLeave
            ? null
            : SnackBarAction(
                label: context.l10n.returnToMushaf,
                onPressed: () {
                  if (!mounted) {
                    _showTab();
                  } else if (!_returnToTab()) {
                    _leaveKhatma(restore: true);
                  }
                },
              ),
      ),
    );
  }

  /// يوم الورد المعروض، لتمييز بداية يوم جديد أثناء القراءة.
  String _day = dayKey(QuranScreen.now());
  Timer? _dayTimer;

  /// يفحص اليوم عند منتصف الليل، فلا يبقى ورد الأمس على الشريط.
  void _watchDay() {
    _dayTimer?.cancel();
    if (!_khatma) return;
    final now = QuranScreen.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _dayTimer = Timer(
      midnight.difference(now) + const Duration(seconds: 1),
      _checkDay,
    );
  }

  /// يُخبر القارئ أن الورد بدأ من جديد وأن ختمته محفوظة، إن تغيّر اليوم.
  void _checkDay() {
    if (!mounted || !_khatma || !_visible) return;
    final now = QuranScreen.now();
    final today = dayKey(now);
    final previous = _day;
    if (today == previous) return;
    _day = today;
    _watchDay();
    final plan = UserDataStore.instance.journey.plan;
    if (plan == null) return;
    setState(() {});
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final read = previous == dayKey(yesterday) ? plan.advancedOn(yesterday) : 0;
    final l = context.l10n;
    final missed = plan.missed(now);
    _showKhatmaNotice(
      missed > 0
          ? l.newPortionMissed(
              missed,
              plan.target(now),
              plan.advanced,
              plan.totalPages,
              onTime: plan.onTime(now),
            )
          : l.newPortionDay(read, plan.advanced, plan.totalPages),
      canLeave: false,
    );
  }

  double _offset(bool mode, int page) {
    final data = UserDataStore.instance.featureState(
      mode ? 'khatma_reader' : 'normal_reader',
    );
    return data['page'] == page ? (data['offset'] as num?)?.toDouble() ?? 0 : 0;
  }

  void _onScroll(int page, double offset) {
    if (!mounted ||
        !_visible ||
        page != _currentPageIndex + 1 ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return;
    }
    _restorePage = page;
    _initialOffset = offset;
    if (_khatma && page != _khatmaPlace) return;
    unawaited(
      UserDataStore.instance.saveReader(_khatma, {
        'page': page,
        'offset': offset,
      }),
    );
  }

  Widget _modeBar() {
    final l = context.l10n;
    final store = UserDataStore.instance;
    final plan = store.journey.plan!;
    final now = QuranScreen.now();
    final missed = plan.missed(now);
    return Material(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.khatmaInDays(plan.days),
                            style: Theme.of(ctx).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          LinearProgressIndicator(value: plan.progress),
                          const SizedBox(height: 12),
                          Text(l.pagesOfTarget(plan.advanced, plan.totalPages)),
                          Text(
                            '${l.todayPortion} · ${l.pagesOfTarget(plan.advancedOn(now), plan.target(now))}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${l.khatmaMode} ${l.digits(plan.advanced)} / ${l.digits(plan.totalPages)}'
                    ' · ${l.todayPortion} ${l.digits(plan.advancedOn(now))} / ${l.digits(plan.target(now))}'
                    '${missed > 0 ? ' · ${l.khatmaMissedShort(missed)}' : ''}',
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: l.exitKhatma,
              onPressed: () {
                if (!_returnToTab()) _leaveKhatma(restore: true);
              },
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late PageController _pageController;

  /// الصفحة الحالية من ٠؛ وفي العرض المزدوج أولى الصفحتين عادةً.
  late int _currentPageIndex;

  /// صفحتان متقابلتان في الشاشات العريضة، فعناصر [PageView] أزواج لا صفحات.
  bool _wide = false;
  bool _tickerEnabled = true;

  /// عنصر [PageView] الذي يعرض [pageIndex].
  int _itemFor(int pageIndex) => _wide ? pageIndex ~/ 2 : pageIndex;

  /// صفحات العنصر [item]، مرقمة من ١.
  List<int> _pagesOf(int item) =>
      _wide ? [item * 2 + 1, item * 2 + 2] : [item + 1];

  int _pageOf(Ayah ayah) => QcfLayout.instance.pageFor(
    ayah,
    UserDataStore.instance.settings.mushafStyle,
  );

  List<Ayah> _ayahsOfMushafPage(int pageNumber) {
    final repo = QuranRepository.instance;
    if (UserDataStore.instance.settings.mushafStyle == MushafStyle.madinah) {
      final qcf = [
        for (final (s, a) in QcfLayout.instance.ayahsStartingOn(pageNumber))
          ?repo.getAyah(s, a),
      ];
      if (qcf.isNotEmpty) return qcf;
    }
    return repo.getPage(pageNumber).ayahs;
  }

  Ayah? _activeSelectedAyah;
  bool _showTopBar = false;
  bool _suppressNextPageTap = false;
  Timer? _suppressTimer;

  /// تُحسب الصفحة مقروءة حين يتقدم القارئ بعدها وقد بقي عليها هذه المدة على
  /// الأقل؛ التصفح السريع والرجوع لا يُحسبان.
  static const _readDwell = Duration(seconds: 15);
  static const _shortPageDwell = Duration(seconds: 5);

  /// حروف أقصر صفحة معتادة؛ ما دونها (كالفاتحة) تكفيه مدة أقصر بقدر نصه.
  static const _fullPageLetters = 390;
  static final _letters = RegExp('[\u0621-\u064a]');

  DateTime _pageShownAt = QuranScreen.now();

  /// ما مضى على كل صفحة قبل مغادرتها، فيُجمع لمن خرج منها وعاد إليها ولا يضيع
  /// بتغيير حجم النافذة.
  final Map<int, Duration> _timeOnPage = {};

  /// مدة آخر بقاء متصل على العنصر الظاهر.
  Duration _lastStay = Duration.zero;

  /// أقل وقت لقراءة [page].
  Duration _dwellFor(int page) {
    final letters = QuranRepository.instance
        .getPage(page)
        .ayahs
        .fold(0, (sum, a) => sum + _letters.allMatches(a.text).length);
    final dwell = _readDwell * (letters / _fullPageLetters).clamp(0.0, 1.0);
    return dwell < _shortPageDwell ? _shortPageDwell : dwell;
  }

  Duration _timeOn(int page) => _timeOnPage[page] ?? Duration.zero;

  /// صفحات [item] التي لم تُحسب بعد؛ وما قبل بداية الختمة ليس منها.
  List<int> _uncounted(int item) {
    final journey = UserDataStore.instance.journey;
    final plan = _khatma ? journey.plan : null;
    final today = journey.dailyPages[dayKey(QuranScreen.now())];
    return [
      for (final page in _pagesOf(item))
        if (plan != null
            ? page >= plan.startPage && !plan.hasRead(page)
            : !(today?.contains(page) ?? false))
          page,
    ];
  }

  /// يضيف وقت العنصر الظاهر إلى صفحاته، قبل تركه أو إخفائه. تُقرأ الصفحتان
  /// المتقابلتان بالترتيب، فيُملأ وقت الأولى ثم ما بعدها.
  void _bankTime() {
    final now = QuranScreen.now();
    var left = now.difference(_pageShownAt);
    _pageShownAt = now;
    _lastStay = _visible ? left : Duration.zero;
    if (!_visible) return;
    for (final page in _uncounted(_itemFor(_currentPageIndex))) {
      final needed = _dwellFor(page) - _timeOn(page);
      if (needed <= Duration.zero) continue;
      final part = left < needed ? left : needed;
      _timeOnPage[page] = _timeOn(page) + part;
      left -= part;
    }
  }

  /// ينتقل موضع الختمة إلى الصفحة بعد البقاء عليها هذه المدة، فلا يجرّه
  /// التقليب السريع.
  static const _settleOnPage = Duration(seconds: 5);
  static const _gapPromptDuration = Duration(seconds: 15);
  Timer? _settleTimer;
  Timer? _gapTimer;
  int _khatmaPlace = 0;

  /// صفحات قُلّبت دون احتساب ولم يُسأل عنها بعد.
  final Set<int> _skipped = {};

  /// الصفحات المعروضة في سؤال الفجوة، من الأصغر.
  List<int> _gap = const [];

  void _clearGap() {
    _gapTimer?.cancel();
    _skipped.clear();
    _gap = const [];
  }

  void _settleLater() {
    _settleTimer?.cancel();
    if (!_khatma || !_visible) return;
    final page = _currentPageIndex + 1;
    if (page == _khatmaPlace && _skipped.isEmpty) return;
    _settleTimer = Timer(_settleOnPage, () {
      if (!mounted || !_khatma || !_visible) return;
      if (page != _currentPageIndex + 1) return;
      if (page != _khatmaPlace) {
        _persistCurrentPagePosition(page, selected: _activeSelectedAyah);
      }
      _askAboutGap();
    });
  }

  void _askAboutGap() {
    final plan = UserDataStore.instance.journey.plan;
    if (plan == null) return;
    final gap =
        _skipped
            .where(
              (p) =>
                  p <= _currentPageIndex &&
                  p >= plan.startPage &&
                  !plan.hasRead(p),
            )
            .toList()
          ..sort();
    if (gap.isEmpty) return;
    // يُسأل عنها مرة واحدة؛ وإن تجاهلها القارئ بقيت غير محسوبة.
    _skipped.clear();
    setState(() => _gap = gap);
    _measureSoon();
    _gapTimer?.cancel();
    _gapTimer = Timer(_gapPromptDuration, () {
      // قارئ الشاشة يحتاج وقتاً ليصل إلى الأزرار، فلا يختفي عنه.
      if (!mounted || MediaQuery.accessibleNavigationOf(context)) return;
      setState(() => _gap = const []);
    });
  }

  Future<void> _countGap() async {
    final gap = _gap;
    setState(_clearGap);
    for (final page in gap) {
      await _recordPage(page, true, 0);
    }
  }

  /// يعود إلى أول صفحة لم تُحسب ويبقى في الختمة.
  void _returnToGap() {
    final index = _gap.first - 1;
    setState(_clearGap);
    if (_itemFor(index) == _itemFor(_currentPageIndex)) {
      setState(() => _currentPageIndex = index);
    } else {
      _ignoreNextPageChange = true;
      _pendingJumpPageIndex = index;
      _pageController.jumpToPage(_itemFor(index));
    }
    _settleTimer?.cancel();
    _persistCurrentPagePosition(index + 1);
  }

  /// «٥٠–٥٤، ٥٦» من صفحات مرتبة.
  String _pageRanges(List<int> pages) {
    final digits = context.l10n.digits;
    final parts = <String>[];
    for (var i = 0; i < pages.length; i++) {
      final first = pages[i];
      while (i + 1 < pages.length && pages[i + 1] == pages[i] + 1) {
        i++;
      }
      parts.add(
        first == pages[i]
            ? digits(first)
            : '${digits(first)}–${digits(pages[i])}',
      );
    }
    return parts.join(context.l10n.isArabic ? '، ' : ', ');
  }

  Widget _gapPrompt() {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: colors.surface,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l.khatmaGap(_gap.length, _pageRanges(_gap))),
                  ),
                  IconButton(
                    tooltip: l.close,
                    onPressed: () => setState(_clearGap),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  FilledButton(
                    onPressed: _countGap,
                    child: Text(l.khatmaGapRead),
                  ),
                  OutlinedButton(
                    onPressed: _returnToGap,
                    child: Text(l.khatmaGapReturn(_gap.first)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// وتُحسب أيضاً إن بقيت على الشاشة هذه المدة، فتُحسب آخر صفحة في الجلسة دون
  /// تقليبها.
  static const _autoCountDwell = Duration(seconds: 40);
  static const _minAutoCount = Duration(seconds: 1);

  /// آخر صفحة قصيرة ولا صفحة بعدها يُتقدّم إليها، فتُحسب بانتظار أقصر.
  static const _lastPageDwell = Duration(seconds: 15);

  /// ما يُنتظر بعد آخر تقليب قبل الحفظ.
  static const _settleDelay = Duration(milliseconds: 500);

  /// الصفحة المعروضة على شريط التمرير أثناء سحبه.
  final ValueNotifier<int?> _sliderPage = ValueNotifier(null);
  Timer? _autoCountTimer;
  Timer? _saveTimer;
  final List<(int, bool, int)> _pagesToCount = [];

  /// حروف المصحف ثقيلة الرسم، فتُرسم مرة في صورة تتحرّك أثناء السحب.
  final _pageSnapshots = SnapshotController();
  ScrollPosition? _pagerPosition;

  /// شجرة الصفحات محفوظة، فتغيّر رقم الصفحة لا يعيد بناءها أثناء السحب.
  Widget? _pager;
  int? _pagerSelectedAyah;
  bool? _pagerIsDark;
  String? _pagerSettingsSig;

  String _settingsSignature() {
    final s = UserDataStore.instance.settings;
    return '${s.quranFontFamily.name}|${s.mushafStyle}|${s.flowingTextScale}|${s.mushafPaperTone}|${s.quranFontSize}';
  }

  /// يُضبط قبل انتقال لم يقم به القارئ (كمزامنة التبويب)، فلا يُحسب ولا يُحفظ
  /// ثانية.
  bool _ignoreNextPageChange = false;

  /// الصفحة المطلوب تثبيتها بعد قفزة برمجية (كي تبقى الزوجية في العرض المزدوج).
  int? _pendingJumpPageIndex;

  /// آخر موضع قراءة تبعه المصحف، لتمييز تغيّر الموضع من غيره.
  int? _lastSavedPage;

  /// آخر آية رُئيت عليها التلاوة، لتتبعها صفحة بصفحة.
  int? _audioAyahId;

  /// يظهر شريط التلاوة وحده والأدوات مخفية: عند بدء التشغيل ثم يختفي، ويبقى
  /// ما دام التشغيل موقوفاً مؤقتاً.
  bool _audioPeek = false;
  Timer? _audioPeekTimer;
  static const _audioPeekDuration = Duration(seconds: 4);

  /// آخر طلب تشغيل رُئي، لتمييز البدء من انتقال التلاوة بين الآيات.
  int _audioRequest = QuranAudio.instance.request;
  bool _audioHeld = false;

  void _updateAudioPeek(QuranAudio audio) {
    if (!audio.active) {
      _audioPeekTimer?.cancel();
      _audioPeek = _audioHeld = false;
      return;
    }
    final started = audio.request != _audioRequest;
    _audioRequest = audio.request;
    // الوقفة بين الآيات وانتهاء الآية الواحدة ليسا إيقافاً من القارئ.
    final held = !audio.playing && !audio.resting && !audio.finished;
    final released = _audioHeld && !held;
    _audioHeld = held;
    if (held) {
      _audioPeekTimer?.cancel();
      _audioPeek = true;
    } else if (started || released) {
      _audioPeek = true;
      _hideAudioPeekLater();
    }
  }

  void _hideAudioPeekLater() {
    _audioPeekTimer?.cancel();
    if (!_audioPeek || _audioHeld) return;
    _audioPeekTimer = Timer(_audioPeekDuration, () {
      // قارئ الشاشة يحتاج وقتاً ليصل إلى الأزرار، فلا يختفي عنه.
      if (!mounted || MediaQuery.accessibleNavigationOf(context)) return;
      setState(() => _audioPeek = false);
    });
  }

  /// يقيس الشريط السفلي، ليقع شريط التلاوة فوقه مباشرة.
  final _bottomBarKey = GlobalKey();
  double _bottomBarHeight = 120;
  static const _audioBarSpace = 76.0;

  /// يقرأ ارتفاع الشريط السفلي بعد رصفه.
  void _measureBottomBar(Duration _) {
    if (!mounted) return;
    final height = _bottomBarKey.currentContext?.size?.height;
    if (height != null && height != _bottomBarHeight) {
      setState(() => _bottomBarHeight = height);
    }
  }

  /// يحسب ما قُرئ من الصفحات المتروكة إن تقدّم القارئ بعدها، كلٌّ بوقتها، ويعيد
  /// هل لم يبق منها شيء.
  bool _maybeCountPage(int fromIndex, int toIndex) {
    final fromItem = _itemFor(fromIndex);
    if (_itemFor(toIndex) != fromItem + 1 || !_visible) return false;
    final pages = _uncounted(fromItem);
    // حُسبت كلها من قبل: يتقدم الموضع إن وقف عندها ولم يمرّ عليها سريعاً.
    if (pages.isEmpty) return _lastStay >= _settleOnPage;
    var all = true;
    for (final page in pages) {
      final spent = _timeOn(page);
      if (spent < _dwellFor(page)) {
        all = false;
        continue;
      }
      _timeOnPage.remove(page);
      _pagesToCount.add((page, _khatma, spent.inSeconds));
    }
    return all;
  }

  /// الحفظ يُعلم كل مستمعي المخزن، فينتظر حتى تستقر الصفحة ولا يقطع حركة التقليب.
  void _saveAfterSettling() {
    _saveTimer?.cancel();
    if (_pagesToCount.isEmpty) return;
    _saveTimer = Timer(_settleDelay, _saveCountedPages);
  }

  Future<void> _saveCountedPages() async {
    final pages = List.of(_pagesToCount);

    _pagesToCount.clear();

    // يُحسب أولاً، فتكتمل الختمة بقراءة صفحتها الأخيرة.
    for (final (page, mode, seconds) in pages) {
      await _recordPage(page, mode, seconds);
    }
  }

  /// يحسب الصفحة مقروءة، ويهنّئ القارئ إن أتمّت ختمته.
  Future<void> _recordPage(int page, bool mode, int seconds) async {
    // قبل الاحتساب، فورد الأمس يُقرأ من الخطة قبل أن يبدأ اليوم الجديد.
    if (mounted) _checkDay();
    final store = UserDataStore.instance;
    final before = store.journey.completedKhatmas;
    final now = QuranScreen.now();
    final old = store.journey.plan;
    await store.recordPageRead(page, now: now, khatma: mode, elapsed: seconds);
    if (!mounted || !mode) return;
    final plan = store.journey.plan;
    if (plan == null) {
      _leaveKhatma();
    } else if (old != null &&
        old.advancedOn(now) < old.target(now) &&
        plan.advancedOn(now) >= plan.target(now)) {
      _showKhatmaNotice(context.l10n.widgetPortionDone);
    }
    if (_khatma) setState(() {});
    final completed = store.journey.completedKhatmas;
    if (completed == before || !mounted) return;
    _showKhatmaNotice(context.l10n.completedKhatmas(completed));
  }

  /// يعيد بدء الانتظار الذي تُحسب بعده الصفحة المعروضة مقروءة.
  void _startAutoCount() {
    _autoCountTimer?.cancel();
    if (!_visible) return;
    final page = _currentPageIndex + 1;
    final pages = _pagesOf(_itemFor(_currentPageIndex));
    final dwell = pages.last == 604 ? _lastPageDwell : _autoCountDwell;
    final left = pages.fold(dwell, (left, page) => left - _timeOn(page));
    _autoCountTimer = Timer(
      left < _minAutoCount ? _minAutoCount : left,
      () async {
        // فقط حين يكون المصحف التبويب أو الصفحة الظاهرة.
        if (!mounted ||
            !_visible ||
            !(ModalRoute.of(context)?.isCurrent ?? true)) {
          return;
        }
        if (_currentPageIndex + 1 != page) return;
        final mode = _khatma;
        for (final shown in pages) {
          _timeOnPage.remove(shown);
          await _recordPage(shown, mode, dwell.inSeconds ~/ pages.length);
        }
      },
    );
  }

  /// يحدد صفحة البداية والآية المستهدفة.
  @override
  void initState() {
    super.initState();
    final repo = QuranRepository.instance;
    final saved = UserDataStore.instance.readingPosition;

    WidgetsBinding.instance.addObserver(this);
    final store = UserDataStore.instance;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _khatma = widget.khatma && store.journey.plan != null;
    int startPage = _khatma
        ? store.khatmaPage
        : widget.initialPage ?? saved.page;
    if (widget.initialPage == null && widget.targetSurahNumber == null) {
      final data = store.featureState(
        _khatma ? 'khatma_reader' : 'normal_reader',
      );
      if (data['page'] == startPage) {
        _restorePage = startPage;
        _initialOffset = _offset(_khatma, startPage);
        if (data['selected'] == true) {
          _activeSelectedAyah = repo.getAyah(
            data['surah'] as int,
            data['ayah'] as int,
          );
        }
      }
    }
    if (widget.targetSurahNumber != null && widget.targetAyahNumber != null) {
      final targetAyah = repo.getAyah(
        widget.targetSurahNumber!,
        widget.targetAyahNumber!,
      );
      if (targetAyah != null) {
        startPage = _pageOf(targetAyah);
        _activeSelectedAyah = targetAyah;
        if (widget.searchQuery != null) {
          _searchMatch = AyahMatch.find(targetAyah, widget.searchQuery!);
        }
      }
    }

    startPage = startPage.clamp(1, 604);
    _currentPageIndex = startPage - 1;
    _khatmaPlace = startPage;
    _pageController = PageController(initialPage: _currentPageIndex);

    if (widget.controlsVisible != null) {
      // كتبويب: تبدأ الأدوات والشريط السفلي ظاهرة ليعرف القارئ كيف يخرج، ويتبع
      // تغيّر الموضع من قارئ فُتح في مكان آخر (من فاصل مثلاً).
      _showTopBar = true;
      widget.controlsVisible!.value = true;
      _lastSavedPage = UserDataStore.instance.readingPosition.page;
      _tabReader = this;
    }
    _pagerSettingsSig = _settingsSignature();
    UserDataStore.instance.addListener(_onStoreChanged);

    _startAutoCount();
    QuranAudio.instance.addListener(_onAudio);
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _watchDay();
      _attachPagerScrolling();
      if (_visible &&
          (_khatma ||
              widget.initialPage != null ||
              widget.targetSurahNumber != null)) {
        _persistCurrentPagePosition(
          _currentPageIndex + 1,
          selected: _activeSelectedAyah,
        );
      }
    });
  }

  /// يعرف عرض الشاشة وتغيّر إظهار التبويب، فيحوّل العرض بأمان ويعيد عدّاد الصفحة.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerEnabled =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (tickerEnabled != _tickerEnabled) {
      _bankTime();
      _tickerEnabled = tickerEnabled;
      if (tickerEnabled) {
        // يعرض تنبيهاً، ولا يصح ذلك أثناء البناء.
        WidgetsBinding.instance.addPostFrameCallback((_) => _checkDay());
      }
      if (tickerEnabled) {
        _startAutoCount();
      } else {
        _autoCountTimer?.cancel();
      }
      _settleLater();
    }

    final wide = QuranScreen.showsSpread(MediaQuery.sizeOf(context));
    if (wide == _wide) return;
    // وقت ما كان ظاهراً يخص صفحاته قبل تغيّر العرض.
    _bankTime();
    _wide = wide;
    _startAutoCount();
    _pager = null;
    _pagerPosition?.isScrollingNotifier.removeListener(_onPagerScrolling);
    _pagerPosition = null;
    _pageSnapshots.allowSnapshotting = false;
    final oldController = _pageController;
    _pageController = PageController(initialPage: _itemFor(_currentPageIndex));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      oldController.dispose();
      _attachPagerScrolling();
    });
  }

  void _attachPagerScrolling() {
    if (!mounted || !_pageController.hasClients) return;
    final position = _pageController.position;
    if (identical(_pagerPosition, position)) return;
    _pagerPosition?.isScrollingNotifier.removeListener(_onPagerScrolling);
    _pagerPosition = position;
    position.isScrollingNotifier.addListener(_onPagerScrolling);
    _pageSnapshots.allowSnapshotting = position.isScrollingNotifier.value;
  }

  void _onPagerScrolling() {
    final scrolling = _pagerPosition?.isScrollingNotifier.value ?? false;
    _pageSnapshots.allowSnapshotting = scrolling;
  }

  /// يتبع التلاوة: يقلب إلى صفحة الآية المتلوّة (دون حسابها مقروءة)، ويقول إن
  /// تعذّر تشغيلها.
  void _onAudio() {
    if (!mounted) return;
    final audio = QuranAudio.instance;
    final visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (audio.failed && visible) {
      audio.failed = false;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(context.l10n.audioFailed, textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    final ayah = audio.current;
    if (ayah != null && ayah.id != _audioAyahId) {
      _audioAyahId = ayah.id;
      final targetIndex = (_pageOf(ayah) - 1).clamp(0, 603);
      final targetItem = _itemFor(targetIndex);
      if (visible && _foreground) {
        if (_khatma && (targetIndex - _currentPageIndex).abs() > 1) {
          if (_returnToTab(page: targetIndex + 1, ayah: ayah)) return;
          _leaveKhatma();
        }
        _persistCurrentPagePosition(targetIndex + 1, selected: ayah);
      }
      if (visible &&
          targetItem != _itemFor(_currentPageIndex) &&
          _pageController.hasClients) {
        _ignoreNextPageChange = true;
        _pendingJumpPageIndex = targetIndex;
        final animate = AppMotion.shouldAnimate(context);
        // في الإطار التالي، فلا تشارك الحركة إعادة بناء الصفحات للآية الجديدة.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_pageController.hasClients) return;
          if (animate) {
            _pageController.animateToPage(
              targetItem,
              duration: AppMotion.normal,
              curve: AppMotion.emphasized,
            );
          } else {
            _pageController.jumpToPage(targetItem);
          }
        });
      } else if (visible &&
          targetItem == _itemFor(_currentPageIndex) &&
          targetIndex != _currentPageIndex) {
        _currentPageIndex = targetIndex;
      }
    }
    if (ayah == null) _audioAyahId = null;
    _updateAudioPeek(audio);
    setState(() {});
    _measureSoon();
  }

  /// يبدأ قياس الشريط السفلي حين تحتاجه التلاوة.
  void _measureSoon() =>
      WidgetsBinding.instance.addPostFrameCallback(_measureBottomBar);

  /// يبدأ التلاوة من الآية المختارة أو أول الصفحة، أو يوقفها مؤقتاً.
  void _toggleListening(int pageNumber) {
    final audio = QuranAudio.instance;
    if (audio.active) {
      audio.toggle();
      return;
    }
    final ayahs = _ayahsOfMushafPage(pageNumber);
    if (ayahs.isEmpty) return;
    listenTo(context, _activeSelectedAyah ?? ayahs.first, onward: true);
  }

  @override
  void dispose() {
    if (identical(_tabReader, this)) _tabReader = null;
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    UserDataStore.instance.removeListener(_onStoreChanged);
    QuranAudio.instance.removeListener(_onAudio);
    _suppressTimer?.cancel();
    _autoCountTimer?.cancel();
    _audioPeekTimer?.cancel();
    _saveTimer?.cancel();
    _settleTimer?.cancel();
    _gapTimer?.cancel();
    _dayTimer?.cancel();
    if (_pagesToCount.isNotEmpty) _saveCountedPages();
    _pagerPosition?.isScrollingNotifier.removeListener(_onPagerScrolling);
    _pageSnapshots.dispose();
    _sliderPage.dispose();
    _pageController.dispose();
    super.dispose();
  }

  /// يتتبع تغيّر موضع القراءة وإعدادات الخط والعرض.
  void _onStoreChanged() {
    if (!mounted) return;
    if (widget.controlsVisible != null) {
      final page = UserDataStore.instance.readingPosition.page.clamp(1, 604);
      if (page != _lastSavedPage) {
        _lastSavedPage = page;
        final targetIndex = page - 1;
        final targetItem = _itemFor(targetIndex);
        if (targetItem != _itemFor(_currentPageIndex) &&
            _pageController.hasClients) {
          _ignoreNextPageChange = true;
          _pendingJumpPageIndex = targetIndex;
          _pageController.jumpToPage(targetItem);
        } else if (targetIndex != _currentPageIndex) {
          setState(() {
            _currentPageIndex = targetIndex;
            _activeSelectedAyah = null;
          });
        }
      }
    }
    final nextSig = _settingsSignature();
    if (nextSig != _pagerSettingsSig) {
      setState(() {
        _pagerSettingsSig = nextSig;
        _pager = null;
      });
    }
  }

  /// عند تقليب الصفحة: يحدّث رقمها ويحفظ الموضع.
  void _onPageChanged(int item) {
    if (item < 0 || item >= (_wide ? 302 : 604)) return;
    final from = _currentPageIndex;
    final pending = _pendingJumpPageIndex;
    _pendingJumpPageIndex = null;
    // الصفحة الزوجية في العرض المزدوج تبقى موضع القراءة عند القفز إليها أو حين لا يتغير الزوج.
    final int index;
    if (pending != null && _itemFor(pending) == item) {
      index = pending;
    } else if (item == _itemFor(from)) {
      index = from;
    } else {
      index = _pagesOf(item).first - 1;
    }
    final programmatic = _ignoreNextPageChange;
    _ignoreNextPageChange = false;
    _bankTime();
    _gapTimer?.cancel();
    setState(() {
      _currentPageIndex = index;
      _activeSelectedAyah = null;
      _gap = const [];
    });
    _startAutoCount();
    if (programmatic) {
      _saveAfterSettling();
      return;
    }
    final counted = _maybeCountPage(from, index);
    if (_khatma && !counted) {
      final fromItem = _itemFor(from);
      for (var i = fromItem; i < item; i++) {
        _skipped.addAll(_pagesOf(i));
      }
      _settleLater();
    } else if (_visible) {
      _persistCurrentPagePosition(index + 1);
      _settleLater();
    }
    _saveAfterSettling();
  }

  /// يحفظ موضع القراءة: الصفحة والسورة والآية.
  void _persistCurrentPagePosition(int pageNumber, {Ayah? selected}) {
    final ayahs = _ayahsOfMushafPage(pageNumber);
    if (ayahs.isEmpty) return;
    if (!_khatma) {
      _saveNormalPosition(
        pageNumber,
        selected: selected,
        active: widget.controlsVisible == null,
      );
      return;
    }
    _khatmaPlace = pageNumber;
    _saveReader(true, pageNumber, selected, ayahs.first, active: true);
  }

  void _saveReader(
    bool khatma,
    int page,
    Ayah? selected,
    Ayah first, {
    required bool active,
    bool keepOffset = true,
  }) {
    final ayah = selected ?? first;
    unawaited(
      UserDataStore.instance.saveReader(khatma, {
        'page': page,
        'offset': keepOffset && page == _restorePage ? _initialOffset : 0.0,
        'selected': selected != null,
        'surah': ayah.surahNumber,
        'ayah': ayah.ayahNumber,
        'active': active,
      }),
    );
  }

  void _saveNormalPosition(int page, {Ayah? selected, required bool active}) {
    final ayahs = _ayahsOfMushafPage(page);
    if (ayahs.isEmpty) return;
    _saveReader(
      false,
      page,
      selected,
      ayahs.first,
      active: active,
      // إزاحة التمرير المحفوظة هنا تخص الختمة لا المصحف العادي.
      keepOffset: !_khatma,
    );
    // حفظ هذا القارئ لا يحرّكه: ربما تقدّم صفحة أخرى منذ بدأ الانتظار.
    _lastSavedPage = page;
    final ayah = selected ?? ayahs.first;
    UserDataStore.instance.saveReadingPosition(
      page: page,
      surahNumber: ayah.surahNumber,
      ayahNumber: ayah.ayahNumber,
    );
  }

  /// اسم أول سورة في الصفحة [page].
  String _surahOfPage(int page) {
    final repo = QuranRepository.instance;
    final ayahs = _ayahsOfMushafPage(page);
    if (ayahs.isNotEmpty) {
      return repo.getSurah(ayahs.first.surahNumber).name;
    }
    final pageData = repo.getPage(page);
    if (pageData.surahNumbers.isNotEmpty) {
      return repo.getSurah(pageData.surahNumbers.first).name;
    }
    return '';
  }

  bool get _canGoPrevious =>
      _wide ? _itemFor(_currentPageIndex) > 0 : _currentPageIndex > 0;

  bool get _canGoNext =>
      _wide ? _itemFor(_currentPageIndex) < 301 : _currentPageIndex < 603;

  /// يتقدّم أو يرجع بمقدار عنصر واحد (صفحة أو صفحتين متقابلتين).
  void _stepPage(int delta) {
    final maxItem = _wide ? 301 : 603;
    final currentItem = _itemFor(_currentPageIndex);
    final targetItem = (currentItem + delta).clamp(0, maxItem);
    if (targetItem == currentItem) return;
    _pendingJumpPageIndex = _pagesOf(targetItem).first - 1;
    _pageController.jumpToPage(targetItem);
  }

  /// يعالج مفاتيح الاتجاه وتقليب الصفحات على سطح المكتب عندما يكون القارئ ظاهراً ونشطاً.
  bool _onHardwareKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    if (!mounted || !_tickerEnabled) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) return false;
    final primaryFocusContext = FocusManager.instance.primaryFocus?.context;
    if (primaryFocusContext != null &&
        (primaryFocusContext.widget is EditableText ||
            primaryFocusContext.findAncestorWidgetOfExactType<EditableText>() !=
                null ||
            (_showTopBar &&
                primaryFocusContext.findAncestorWidgetOfExactType<Slider>() !=
                    null))) {
      return false;
    }
    final key = event.logicalKey;
    // المصحف يبدأ من اليمين إلى اليسار: السهم الأيسر وPageDown للتقدّم، والأيمن وPageUp للرجوع.
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.pageDown) {
      _stepPage(1);
      return true;
    }
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.pageUp) {
      _stepPage(-1);
      return true;
    }
    return false;
  }

  void _jumpToPageIndex(
    int targetIndex, {
    Ayah? selectedAyah,
    bool restore = false,
  }) {
    if (!restore && _returnToTab(page: targetIndex + 1, ayah: selectedAyah)) {
      return;
    }
    _leaveKhatma();
    if (!restore) {
      _initialOffset = 0;
    }
    _ignoreNextPageChange =
        _pageController.hasClients &&
        _itemFor(targetIndex) != _itemFor(_currentPageIndex);
    _persistCurrentPagePosition(targetIndex + 1, selected: selectedAyah);
    final targetItem = _itemFor(targetIndex);
    if (!_pageController.hasClients ||
        targetItem == _itemFor(_currentPageIndex)) {
      _pendingJumpPageIndex = null;
      if (targetIndex == _currentPageIndex &&
          selectedAyah == _activeSelectedAyah) {
        return;
      }
      setState(() {
        _currentPageIndex = targetIndex;
        _activeSelectedAyah = selectedAyah;
      });
      _pageShownAt = QuranScreen.now();
      _startAutoCount();
      return;
    }
    _pendingJumpPageIndex = targetIndex;
    _pageController.jumpToPage(targetItem);
    if (selectedAyah != null) {
      setState(() {
        _activeSelectedAyah = selectedAyah;
      });
    }
  }

  /// ينتقل إلى الصفحة [mushafPage] (١..٦٠٤).
  void _jumpToMushafPage(int mushafPage) {
    _jumpToPageIndex(mushafPage.clamp(1, 604) - 1);
  }

  /// ينتقل إلى صفحة الآية ويميّزها.
  void _jumpToAyah(Ayah ayah) {
    _jumpToPageIndex((_pageOf(ayah) - 1).clamp(0, 603), selectedAyah: ayah);
  }

  /// يبرز الآية لحظة لمسها.
  void _handleAyahHighlight(Ayah ayah) {
    setState(() {
      _activeSelectedAyah = ayah;
    });
  }

  /// يزيل الإبراز إن رُفع الإصبع مبكراً.
  void _handleAyahHighlightClear(Ayah ayah) {
    if (_activeSelectedAyah?.id == ayah.id) {
      setState(() {
        _activeSelectedAyah = null;
      });
    }
  }

  /// النقر على الآية: يلغي التحديد، أو يُظهر الأدوات ويخفيها.
  void _handleAyahTap(Ayah ayah) {
    // لمس آية أثناء التقليب السريع لا يجرّ موضع الختمة.
    if (!_khatma || _pageOf(ayah) == _khatmaPlace) {
      _persistCurrentPagePosition(_pageOf(ayah), selected: ayah);
    }
    if (_activeSelectedAyah != null) {
      setState(() {
        _activeSelectedAyah = null;
      });
    }
    _suppressNextPageTap = false;
    _toggleTopBar();
  }

  /// الضغط المطوّل: يفتح الوردة الثمانية عند الإصبع مع اهتزاز خفيف.
  Future<void> _handleAyahLongPress(Ayah ayah, {Offset? at}) async {
    // لمس آية أثناء التقليب السريع لا يجرّ موضع الختمة.
    if (!_khatma || _pageOf(ayah) == _khatmaPlace) {
      _persistCurrentPagePosition(_pageOf(ayah), selected: ayah);
    }
    _suppressNextPageTap = true;
    setState(() {
      _activeSelectedAyah = ayah;
    });

    unawaited(HapticFeedback.mediumImpact());

    await AyahRosette.show(context, ayah, at: at);

    if (mounted) {
      setState(() {
        _activeSelectedAyah = null;
      });
      _suppressTimer?.cancel();
      _suppressTimer = Timer(const Duration(milliseconds: 300), () {
        if (mounted) _suppressNextPageTap = false;
      });
    }
  }

  /// يفتح البحث، وينتقل إلى الآية المختارة عند العودة.
  Future<void> _openSearch() async {
    var query = '';
    final selectedAyah = await Navigator.of(context).push<Ayah>(
      MaterialPageRoute(
        builder: (_) => SearchScreen(
          returnToCaller: true,
          onQuerySelected: (value) => query = value,
        ),
      ),
    );
    if (selectedAyah != null && mounted) {
      setState(() => _searchMatch = AyahMatch.find(selectedAyah, query));
      _jumpToAyah(selectedAyah);
    }
  }

  /// النقر على الصفحة يُظهر الأدوات أو يخفيها.
  void _toggleTopBar() {
    if (_suppressNextPageTap) {
      _suppressNextPageTap = false;
      return;
    }
    // إن كانت آية محددة، يُلغى التحديد دون تبديل الأدوات.
    if (_activeSelectedAyah != null) {
      setState(() {
        _activeSelectedAyah = null;
      });
      return;
    }
    setState(() {
      _showTopBar = !_showTopBar;
      // إخفاء الأدوات يخفي الشريط معها، إلا إن كان التشغيل موقوفاً.
      if (!_showTopBar && !_audioHeld) _audioPeek = false;
    });
    widget.controlsVisible?.value = _showTopBar;
  }

  /// الشريط العلوي: القائمة، والاستماع، ووضع التأمل، والبحث، والمعاني، وطريقة
  /// العرض.
  Widget _buildTopBar(BuildContext context, int currentPageNumber) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return ClipRect(
      child: BackdropFilter.grouped(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: (isDark ? AppColors.darkSurface : AppColors.lightSurface)
                .withValues(alpha: isDark ? 0.85 : 0.88),
            border: Border(
              bottom: BorderSide(
                color: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
                    .withValues(alpha: 0.8),
                width: AppTokens.borderRegular,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FuturisticIconButton(
                icon: AppIcons.list,
                tooltip: context.l10n.mushafMenu,
                size: 38,
                iconSize: 20,
                onTap: () => _scaffoldKey.currentState?.openDrawer(),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // الاستماع من الآية المختارة، أو أول الصفحة.
                  ListenableBuilder(
                    listenable: QuranAudio.instance,
                    builder: (context, _) {
                      final audio = QuranAudio.instance;
                      return FuturisticIconButton(
                        icon: audio.playing
                            ? AppIcons.pauseFill
                            : (audio.active
                                  ? AppIcons.headphonesFill
                                  : AppIcons.headphones),
                        tooltip: audio.playing ? l10n.pauseAudio : l10n.listen,
                        size: 38,
                        iconSize: 20,
                        iconColor: audio.active ? primary : null,
                        onTap: () => _toggleListening(currentPageNumber),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  // وضع التأمل: آية واحدة في كل مرة.
                  FuturisticIconButton(
                    icon: AppIcons.personSimpleTaiChi,
                    tooltip: l10n.focusMode,
                    size: 38,
                    iconSize: 20,
                    onTap: () {
                      final ayahs = _ayahsOfMushafPage(currentPageNumber);
                      if (ayahs.isEmpty) return;
                      FocusModeScreen.open(
                        context,
                        _activeSelectedAyah ?? ayahs.first,
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  FuturisticIconButton(
                    icon: AppIcons.magnifyingGlass,
                    tooltip: l10n.search,
                    size: 38,
                    iconSize: 20,
                    onTap: _openSearch,
                  ),
                  const SizedBox(width: 8),
                  // طريقة عرض المصحف (Aa)؛ والحجم تلقائي.
                  FuturisticIconButton(
                    icon: AppIcons.textAa,
                    tooltip: l10n.mushafStyleTitle,
                    size: 38,
                    iconSize: 20,
                    onTap: _showFontSizeDialog,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// الشريط السفلي: السورة والجزء، والانتقال بين الصفحات.
  Widget _buildBottomBar(BuildContext context, int currentPageNumber) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = QuranRepository.instance;
    // أثناء السحب يُظهر الشريط الصفحة المقصودة، ويقفز المصحف إليها عند رفع
    // الإصبع.
    final l10n = context.l10n;
    final displayedAyahs = _ayahsOfMushafPage(currentPageNumber);
    final firstAyah = displayedAyahs.isNotEmpty ? displayedAyahs.first : null;
    final surahName = firstAyah != null
        ? repo.getSurah(firstAyah.surahNumber).name
        : '';
    final juzNumber =
        firstAyah?.juz ?? repo.getPage(currentPageNumber).juzNumber;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
            boxShadow: AppTokens.cardShadow(isDark: isDark, glowColor: primary),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
            child: BackdropFilter.grouped(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color:
                      (isDark ? AppColors.darkSurface : AppColors.lightSurface)
                          .withValues(alpha: isDark ? 0.85 : 0.88),
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                    width: AppTokens.borderRegular,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // السورة والجزء، وشارة الصفحة.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            surahName.isNotEmpty
                                ? '$surahName • ${l10n.juzNumber(juzNumber)}'
                                : l10n.juzNumber(juzNumber),
                            style: TextStyle(
                              fontFamily: 'IBMPlexSansArabic',
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // الصفحة الحالية (تفتح حوار الانتقال).
                        InkWell(
                          onTap: _showJumpToPageDialog,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusPill,
                          ),
                          child: ValueListenableBuilder<int?>(
                            valueListenable: _sliderPage,
                            builder: (context, dragged, _) => FuturisticBadge(
                              label: l10n.pageAbbrOfTotal(
                                dragged ?? currentPageNumber,
                                604,
                              ),
                              color: isDark
                                  ? AppColors.electricGold
                                  : AppColors.lightPrimary,
                              showDot: true,
                              isCompact: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // الصفحة السابقة، والشريط، والتالية.
                    Row(
                      children: [
                        // السابقة: الأيقونة تنعكس في RTL فتشير لليمين.
                        FuturisticIconButton(
                          icon: AppIcons.caretLeft,
                          tooltip: context.l10n.previousPage,
                          size: 36,
                          iconSize: 22,
                          isEnabled: _canGoPrevious,
                          onTap: () => _stepPage(-1),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 9,
                                elevation: 2,
                                pressedElevation: 4,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 20,
                              ),
                              overlayColor:
                                  (isDark
                                          ? AppColors.cyberEmerald
                                          : AppColors.lightPrimary)
                                      .withValues(alpha: 0.14),
                              // رقم الصفحة واسم السورة فوق الإصبع أثناء السحب.
                              showValueIndicator: ShowValueIndicator.onDrag,
                              valueIndicatorShape:
                                  const RectangularSliderValueIndicatorShape(),
                              valueIndicatorColor: isDark
                                  ? AppColors.cyberEmerald
                                  : AppColors.lightPrimary,
                              valueIndicatorTextStyle: TextStyle(
                                fontFamily: 'IBMPlexSansArabic',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.darkBackground
                                    : Colors.white,
                              ),
                              activeTrackColor: isDark
                                  ? AppColors.cyberEmerald
                                  : AppColors.lightPrimary,
                              inactiveTrackColor:
                                  (isDark
                                          ? AppColors.darkBorder
                                          : AppColors.lightBorder)
                                      .withValues(alpha: 0.5),
                              thumbColor: isDark
                                  ? AppColors.cyberEmerald
                                  : AppColors.lightPrimary,
                            ),
                            // الشريط وحده يُعاد بناؤه أثناء السحب.
                            child: ValueListenableBuilder<int?>(
                              valueListenable: _sliderPage,
                              builder: (context, dragged, _) {
                                final page = dragged ?? currentPageNumber;
                                return Slider(
                                  value: page.toDouble().clamp(1.0, 604.0),
                                  min: 1.0,
                                  max: 604.0,
                                  // بلا divisions: ٦٠٣ علامة كانت تُرسم في كل إطار
                                  // من السحب، والرقم يُقرّب في onChanged.
                                  label:
                                      '${l10n.pageAbbr(page)} · ${_surahOfPage(page)}',
                                  onChanged: (val) =>
                                      _sliderPage.value = val.round(),
                                  onChangeEnd: (val) {
                                    _sliderPage.value = null;
                                    final targetPage = val.round();
                                    if (targetPage != currentPageNumber) {
                                      _jumpToMushafPage(targetPage);
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        // التالية: الأيقونة تنعكس في RTL فتشير لليسار.
                        FuturisticIconButton(
                          icon: AppIcons.caretRight,
                          tooltip: context.l10n.nextPage,
                          size: 36,
                          iconSize: 22,
                          isEnabled: _canGoNext,
                          onTap: () => _stepPage(1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// صفحات المصحف، ولا تُبنى من جديد إلا إن تغيّرت الآية المحددة أو السطوع أو إعدادات الخط والعرض.
  Widget _pagerFor(bool isDark) {
    final selected = (_activeSelectedAyah ?? QuranAudio.instance.current)?.id;
    final settingsSig = _settingsSignature();
    if (_pager == null ||
        selected != _pagerSelectedAyah ||
        isDark != _pagerIsDark ||
        settingsSig != _pagerSettingsSig) {
      _pagerSelectedAyah = selected;
      _pagerIsDark = isDark;
      _pagerSettingsSig = settingsSig;
      _pager = _buildPager(isDark);
    }
    return _pager!;
  }

  /// صفحة المصحف [pageNumber]، تتحرّك صورةً أثناء السحب.
  Widget _mushafPage(int pageNumber) => SnapshotWidget(
    controller: _pageSnapshots,
    mode: SnapshotMode.permissive,
    child: QuranPageView(
      key: ValueKey('mushaf_page_${pageNumber}_${_pagerSettingsSig}_$_khatma'),
      page: QuranRepository.instance.getPage(pageNumber),
      pageNumber: pageNumber,
      initialOffset: pageNumber == _restorePage ? _initialOffset : 0,
      onOffset: (offset) => _onScroll(pageNumber, offset),
      selectedAyah: _activeSelectedAyah ?? QuranAudio.instance.current,
      onAyahTap: _handleAyahTap,
      onAyahLongPress: _handleAyahLongPress,
      onAyahHighlight: _handleAyahHighlight,
      onAyahHighlightClear: _handleAyahHighlightClear,
    ),
  );

  Widget _buildPager(bool isDark) {
    return SafeArea(
      // تبويب المصحف يمتد تحت الشريط السفلي، فالحافة حافة الشاشة لا الشريط.
      bottom: false,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _toggleTopBar,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: PageView.builder(
            key: ValueKey('mushaf_pager_$_wide'),
            controller: _pageController,
            physics: const _MushafPagePhysics(),
            // العنصران المجاوران جاهزان قبل أن يبدأ السحب.
            allowImplicitScrolling: true,
            itemCount: _wide ? 302 : 604,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) => RepaintBoundary(
              child: _SettledPage(
                key: ValueKey('settled_${index}_$_pagerSettingsSig'),
                controller: _pageController,
                index: index,
                madinahPage:
                    UserDataStore.instance.settings.mushafStyle ==
                        MushafStyle.madinah
                    ? _pagesOf(index).first
                    : null,
                child: _wide
                    ? _mushafSpread(index, isDark)
                    : _mushafPage(index + 1),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// صفحتان متقابلتان كالمصحف المطبوع: الفردية يميناً والزوجية يساراً.
  Widget _mushafSpread(int spread, bool isDark) {
    final [right, left] = _pagesOf(spread);
    return Row(
      children: [
        Expanded(child: _mushafPage(right)),
        Container(
          width: 1.0,
          color: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
              .withValues(alpha: 0.5),
        ),
        Expanded(child: _mushafPage(left)),
      ],
    );
  }

  AyahMatch? _searchMatch;
  @override
  Widget build(BuildContext context) =>
      SearchFlash(match: _searchMatch, child: _reader(context));
  Widget _reader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentPageNumber = _currentPageIndex + 1;
    final shouldAnimate = AppMotion.shouldAnimate(context);

    return PopScope<Object?>(
      onPopInvokedWithResult: (popped, _) {
        if (popped && !_khatma && widget.controlsVisible == null) {
          unawaited(
            UserDataStore.instance.saveReader(false, {'active': false}),
          );
        }
      },
      child: Directionality(
        textDirection: context.currentLanguage.direction,
        child: Scaffold(
          key: _scaffoldKey,
          resizeToAvoidBottomInset: false,
          drawer: QuranSideMenu(
            currentPage: currentPageNumber,
            onPageSelected: _jumpToMushafPage,
          ),
          onDrawerChanged: (isOpen) {
            _bankTime();
            _drawer = isOpen;
            if (!isOpen) _checkDay();
            _startAutoCount();
            _settleLater();
            widget.controlsVisible?.value = isOpen ? false : _showTopBar;
          },
          appBar: _khatma && UserDataStore.instance.journey.plan != null
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(48),
                  child: _modeBar(),
                )
              : null,
          body: Stack(
            children: [
              Positioned.fill(child: _pagerFor(isDark)),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: IgnorePointer(
                    ignoring: !_showTopBar,
                    child: AnimatedOpacity(
                      opacity: _showTopBar ? 1.0 : 0.0,
                      duration: shouldAnimate
                          ? AppMotion.chrome
                          : Duration.zero,
                      curve: Curves.easeInOut,
                      child: _buildTopBar(context, currentPageNumber),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  top: false,
                  child: IgnorePointer(
                    ignoring: !_showTopBar,
                    child: AnimatedOpacity(
                      opacity: _showTopBar ? 1.0 : 0.0,
                      duration: shouldAnimate
                          ? AppMotion.chrome
                          : Duration.zero,
                      curve: Curves.easeInOut,
                      child: KeyedSubtree(
                        key: _bottomBarKey,
                        child: _buildBottomBar(context, currentPageNumber),
                      ),
                    ),
                  ),
                ),
              ),

              // شرح المصحف عند أول فتح.
              const Positioned(
                left: 0,
                top: 0,
                child: GuideAutoShow(topic: GuideTopic.mushaf),
              ),

              if (_khatma && _gap.isNotEmpty)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom:
                      MediaQuery.paddingOf(context).bottom +
                      16 +
                      (_showTopBar || QuranAudio.instance.active
                          ? _bottomBarHeight
                          : 0) +
                      (QuranAudio.instance.active ? _audioBarSpace : 0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: _gapPrompt(),
                    ),
                  ),
                ),

              // التلاوة، تتلاشى مع بقية عناصر التحكم في موضع ثابت دون أي حركة.
              Positioned(
                left: 12,
                right: 12,
                bottom:
                    MediaQuery.paddingOf(context).bottom +
                    _bottomBarHeight +
                    16,
                child: IgnorePointer(
                  ignoring: !_showTopBar && !_audioPeek,
                  child: AnimatedOpacity(
                    opacity: _showTopBar || _audioPeek ? 1.0 : 0.0,
                    duration: shouldAnimate ? AppMotion.chrome : Duration.zero,
                    curve: Curves.easeInOut,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        // استعماله يمدّ ظهوره.
                        child: Listener(
                          onPointerDown: (_) => _hideAudioPeekLater(),
                          child: const AudioBar(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// تقليب صفحة ينتهي بسرعة ودون ارتداد، فيتبع الإصبع مباشرة.
class _MushafPagePhysics extends PageScrollPhysics {
  const _MushafPagePhysics({super.parent});

  @override
  _MushafPagePhysics applyTo(ScrollPhysics? ancestor) =>
      _MushafPagePhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.4,
    stiffness: 180,
    ratio: 1.05,
  );
}

/// صفحة تُخلق أثناء السحب تُرجأ حتى يهدأ، فلا يقطع بناؤها حركة الصفحة الظاهرة.
///
/// تقع خارج الشاشة، فلا يرى القارئ انتظارها؛ وإن واصل التقليب بُنيت قبل أن
/// تظهر.
class _SettledPage extends StatefulWidget {
  final PageController controller;
  final int index;
  final Widget child;
  final int? madinahPage;

  const _SettledPage({
    super.key,
    required this.controller,
    required this.index,
    required this.child,
    this.madinahPage,
  });

  @override
  State<_SettledPage> createState() => _SettledPageState();
}

class _SettledPageState extends State<_SettledPage> {
  bool _ready = true;
  bool _finishing = false;
  Timer? _prepareTimer;
  int _prepareGeneration = 0;

  ScrollPosition get _position => widget.controller.position;

  @override
  void initState() {
    super.initState();
    if (!widget.controller.hasClients) return;
    if (!_position.isScrollingNotifier.value && !_isNextMadinahPage) return;
    _ready = false;
    widget.controller.addListener(_check);
    _position.isScrollingNotifier.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
  }

  double get _currentPage =>
      (_position.hasPixels && _position.hasContentDimensions
          ? widget.controller.page
          : null) ??
      widget.controller.initialPage.toDouble();

  bool get _isNextMadinahPage =>
      widget.madinahPage != null && widget.index == _currentPage.round() + 1;

  void _stopListening() {
    widget.controller.removeListener(_check);
    if (widget.controller.hasClients) {
      _position.isScrollingNotifier.removeListener(_check);
    }
  }

  void _cancelPreparation() {
    _prepareTimer?.cancel();
    _prepareTimer = null;
    _prepareGeneration++;
  }

  void _makeReady() {
    if (_finishing || _ready) return;
    _finishing = true;
    _cancelPreparation();
    _stopListening();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _ready = true);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _check() {
    if (!widget.controller.hasClients || _finishing) return;
    final near = (_currentPage - widget.index).abs() < 1;
    if (_position.isScrollingNotifier.value && !near) {
      _cancelPreparation();
      return;
    }
    if (near || !_isNextMadinahPage) {
      _makeReady();
      return;
    }
    if (_prepareTimer != null) return;
    final generation = ++_prepareGeneration;
    bool canPrepare() =>
        mounted &&
        generation == _prepareGeneration &&
        widget.controller.hasClients &&
        !_position.isScrollingNotifier.value &&
        _isNextMadinahPage &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);

    _prepareTimer = Timer(const Duration(milliseconds: 80), () async {
      await QcfPageBody.preparePage(
        widget.madinahPage!,
        shouldContinue: canPrepare,
      );
      if (mounted && generation == _prepareGeneration) _makeReady();
    });
  }

  @override
  void dispose() {
    _cancelPreparation();
    if (!_ready) _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ready ? widget.child : const SizedBox.expand();
}
