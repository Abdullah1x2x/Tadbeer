import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../app/localization.dart';
import '../../app/main_shell.dart';
import '../../core/theme/theme.dart';
import '../../core/design_system/design_system.dart';
import '../../data/models/reading_journey.dart';
import '../../data/storage/user_data_store.dart';
import '../../core/utils/arabic_search_normalizer.dart';
import '../continue/continue_card.dart';
import '../daily/ayah_of_day_card.dart';
import '../prayer/prayer_times_screen.dart';
import '../journey/journey_screen.dart';

import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

import '../onboarding/tour/home_walkthrough.dart';
import '../tadbeer/commitment_card.dart';
import '../../data/quran/quran_repository.dart';
import '../quran/screens/quran_screen.dart';
import '../search/search_provider.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../../core/design_system/app_icons.dart';

/// الشاشة الرئيسية.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: UserDataStore.instance,
    builder: (context, _) => _buildHome(context),
  );

  Widget _buildHome(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: context.currentLanguage.direction,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: PatternBackground(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // نحجز ارتفاع البطاقات الاختيارية قبل توزيع الفراغ، وتبقى
                // المساحة الزائدة للآية بدلاً من توسيع الفواصل بلا حد.
                final available =
                    constraints.maxHeight -
                    (ContinueCard.hasActivity(context) ? 68 : 0) -
                    (UserDataStore.instance.pendingCommitment() != null
                        ? 140
                        : 0);
                final isCompact = available < 720;
                final isVeryCompact = available < 590;
                final paddingH = (constraints.maxWidth * .045).clamp(
                  12.0,
                  22.0,
                );
                final gap = ((available - 390) / 32).clamp(7.0, 14.0);
                final paddingV = gap * .8;

                // الصفحة بقدر الشاشة ولا تُمرّر: بطاقة الآية تأخذ ما تتركه
                // البطاقات الأخرى. وإن قلّ ذلك عن أطول آية اليوم (شاشة قصيرة
                // بكل البطاقات، أو نص كبير جداً) صغرت الصفحة كلها لتسعها.
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: paddingH,
                    vertical: paddingV,
                  ),
                  child: FitScreen(
                    maxWidth: 580,
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTopBar(
                            context,
                            l10n,
                            isDark,
                            isCompact: isCompact,
                            isVeryCompact: isVeryCompact,
                          ),
                          SizedBox(height: gap),
                          HomePrayerStrip(key: HomeWalkthrough.prayerCard),
                          SizedBox(height: gap),

                          // آية اليوم مع سؤال تدبر، بما بقي من الارتفاع.
                          Expanded(
                            child: _HeightFloor(
                              heightFor: (width) =>
                                  AyahOfTheDayCard.minHeight(context, width),
                              child: KeyedSubtree(
                                key: HomeWalkthrough.ayahCard,
                                child: const AyahOfTheDayCard(),
                              ),
                            ),
                          ),
                          // يبرز ظل بطاقة الآية أسفلها.
                          SizedBox(height: gap + 5),

                          // سؤال عمّا التزم به القارئ في وقفة سابقة.
                          CommitmentCard(gap: gap),

                          // المصحف ورحلة القراءة.
                          Column(
                            key: HomeWalkthrough.quranCard,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // مع الختمة تكفي بطاقتها؛ والمصحف العادي في
                              // الشريط السفلي.
                              if (UserDataStore.instance.journey.plan ==
                                  null) ...[
                                _QuranHeroCard(
                                  onTap: () {
                                    if (MainShell.selectTab(
                                      context,
                                      ShellTab.quran,
                                    )) {
                                      return;
                                    }
                                    final pos =
                                        UserDataStore.instance.readingPosition;
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            QuranScreen(initialPage: pos.page),
                                      ),
                                    );
                                  },
                                  isCompact: isCompact,
                                  isVeryCompact: isVeryCompact,
                                ),
                                SizedBox(height: gap),
                              ],
                              _ReadingJourneyCard(isVeryCompact: isVeryCompact),
                            ],
                          ),
                          // آخر ما توقف عنده القارئ، ويختفي إن لم يوجد.
                          ContinueCard(limit: 1, gap: gap),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// الشريط العلوي: اسم التطبيق والبحث والإعدادات.
  Widget _buildTopBar(
    BuildContext context,
    AppStrings l10n,
    bool isDark, {
    required bool isCompact,
    required bool isVeryCompact,
  }) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.asset(
            'assets/icons/app_logo.png',
            width: isVeryCompact ? 34 : 40,
            height: isVeryCompact ? 34 : 40,
            cacheWidth: 120,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            l10n.appName,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: isVeryCompact ? 22 : (isCompact ? 24 : 26),
              fontWeight: FontWeight.bold,
              height: 1.3,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightPrimary,
            ),
          ),
        ),
        FuturisticIconButton(
          key: HomeWalkthrough.searchBar,
          onLongPress: () => _showSearchFilterSheet(context),
          icon: AppIcons.magnifyingGlass,
          tooltip: l10n.search,
          size: isVeryCompact ? 36 : (isCompact ? 40 : 42),
          iconSize: isVeryCompact ? 18 : (isCompact ? 19 : 20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          ),
        ),
        const SizedBox(width: 8),
        FuturisticIconButton(
          icon: AppIcons.gear,
          tooltip: l10n.settings,
          size: isVeryCompact ? 36 : (isCompact ? 40 : 42),
          iconSize: isVeryCompact ? 18 : (isCompact ? 19 : 20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          },
        ),
      ],
    );
  }

  /// لوحة لاختيار نوع البحث مباشرة.
  void _showSearchFilterSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final l10n = context.l10n;
    final providers = SearchRegistry.instance.providers;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
                        AppIcons.slidersHorizontal,
                        color: primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.filterSearchTitle,
                        style: TextStyle(
                          fontFamily: 'IBMPlexSansArabic',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightPrimaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.selectSearchSection,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.nightSubtitle
                          : AppColors.daySubtitle,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(AppIcons.globe, size: 16),
                        label: Text(l10n.searchAll),
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SearchScreen(),
                            ),
                          );
                        },
                      ),
                      ...providers.map((p) {
                        return ActionChip(
                          avatar: Icon(p.icon, size: 16),
                          label: Text(p.getSectionTitle(context)),
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    SearchScreen(initialProviderId: p.id),
                              ),
                            );
                          },
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// بطاقة المصحف: السورة والصفحة الحالية.
class _QuranHeroCard extends StatelessWidget {
  final VoidCallback onTap;
  final bool isCompact;
  final bool isVeryCompact;

  const _QuranHeroCard({
    required this.onTap,
    this.isCompact = false,
    this.isVeryCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pos = UserDataStore.instance.readingPosition;
    final surah = QuranRepository.instance.getSurah(pos.surahNumber);
    final readingSubtitle = context.l10n.readingPosition(
      surah.name,
      context.currentLanguage == AppLanguage.arabic
          ? ArabicSearchNormalizer.toArabicDigits(pos.page)
          : pos.page,
    );

    final padH = isVeryCompact ? 12.0 : 16.0;
    final padV = isVeryCompact ? 7.0 : (isCompact ? 9.5 : 13.0);
    final badgeDim = isVeryCompact ? 36.0 : (isCompact ? 40.0 : 46.0);
    final iconDim = isVeryCompact ? 19.0 : (isCompact ? 21.0 : 24.0);
    final titleSize = isVeryCompact ? 16.0 : (isCompact ? 17.0 : 18.0);
    final subtitleSize = isVeryCompact ? 11.0 : (isCompact ? 11.8 : 12.5);
    final goldAccent = AppColors.accentGold(context);

    return FuturisticCard(
      onTap: onTap,
      showTopAccentGlow: true,
      accentColor: goldAccent,
      borderRadius: AppTokens.radiusXl,
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      child: Row(
        children: [
          Container(
            width: badgeDim,
            height: badgeDim,
            decoration: BoxDecoration(
              color: AppColors.primary(context)
                  .withValues(alpha: isDark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              border: Border.all(
                color: goldAccent.withValues(alpha: isDark ? 0.45 : 0.35),
                width: AppTokens.borderRegular,
              ),
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: goldAccent.withValues(alpha: 0.15),
                        blurRadius: 8,
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              FlutterIslamicIcons.quran2,
              color: isDark ? goldAccent : AppColors.primary(context),
              size: iconDim,
            ),
          ),
          SizedBox(width: isVeryCompact ? 10 : 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.quran,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(width: AppTokens.spaceXs),
                      FuturisticBadge(
                        label: UserDataStore.instance.readingNotStarted
                            ? context.l10n.khatmaStartNow
                            : context.l10n.resumeReading,
                        color: goldAccent,
                        showDot: true,
                        isCompact: isVeryCompact,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  readingSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: subtitleSize,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            AppIcons.caretLeft,
            size: isVeryCompact ? 12 : 14,
            color: goldAccent.withValues(alpha: 0.85),
          ),
        ],
      ),
    );
  }
}

/// بطاقة رحلة القراءة، تعرض السلسلة وورد اليوم وتقدّم الختمة.
class _ReadingJourneyCard extends StatelessWidget {
  final bool isVeryCompact;

  const _ReadingJourneyCard({required this.isVeryCompact});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final journey = UserDataStore.instance.journey;
    final now = DateTime.now();
    final plan = journey.plan;
    final streak = journey.streak(now);
    if (plan != null) return _khatma(context, plan, journey, now, streak);
    final secondary = AppColors.textSecondary(context);
    final gold = AppColors.accentGold(context);
    return FuturisticCard(
      borderRadius: AppTokens.radiusXl,
      padding: EdgeInsets.symmetric(
        horizontal: isVeryCompact ? 12 : 16,
        vertical: isVeryCompact ? 7 : 10,
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const JourneyScreen()),
      ),
      child: Row(
        children: [
          Container(
            width: isVeryCompact ? 36 : 42,
            height: isVeryCompact ? 36 : 42,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Icon(AppIcons.chartLineUp, size: 21, color: gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.myJourney,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isVeryCompact ? 13 : 14,
                  ),
                ),
                Text(
                  l10n.startKhatmaTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: secondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _streak(l10n, streak),
          const SizedBox(width: 10),
          Icon(AppIcons.caretLeft, size: 14, color: gold),
        ],
      ),
    );
  }

  Widget _streak(AppStrings l10n, int streak) => Semantics(
    label: '${l10n.digits(streak)} ${l10n.streakDays}',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          AppIcons.fire,
          color: const Color(0xFFE07A3F),
          size: isVeryCompact ? 17 : 19,
        ),
        const SizedBox(width: 4),
        Text(
          l10n.digits(streak),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );

  /// بطاقة الختمة الجارية: موضعها وورد اليوم وزر يستكملها مباشرة، وتُميّز حتى
  /// يكتمل الورد.
  Widget _khatma(
    BuildContext context,
    KhatmaPlan plan,
    ReadingJourney journey,
    DateTime now,
    int streak,
  ) {
    final l10n = context.l10n;
    final gold = AppColors.accentGold(context);
    final page = UserDataStore.instance.khatmaPage;
    final repo = QuranRepository.instance;
    final surah = repo.getSurah(repo.getPage(page).ayahs.first.surahNumber);
    final read = journey.portionPagesOn(now);
    final target = plan.target(now);
    final done = read >= target;
    final notStarted = plan.advanced == 0 && page == plan.startPage;
    return FuturisticCard(
      borderRadius: AppTokens.radiusXl,
      accentColor: done ? null : gold,
      isSelected: !done,
      padding: EdgeInsets.symmetric(
        horizontal: isVeryCompact ? 12 : 16,
        vertical: isVeryCompact ? 3 : 6,
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const JourneyScreen()),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${l10n.myKhatma} · ${surah.name}، ${l10n.pageAbbr(page)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isVeryCompact ? 13 : 14,
                  ),
                ),
                Row(
                  children: [
                    if (done) ...[
                      Icon(
                        AppIcons.checkCircleFill,
                        size: 15,
                        color: AppColors.statusSuccess,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Text(
                        done
                            ? l10n.widgetPortionDone
                            : '${l10n.todayPortion} ${l10n.digits(read)} / ${l10n.digits(target)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                    _streak(l10n, streak),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (read / target).clamp(0.0, 1.0),
                    minHeight: 4,
                    color: gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: () => QuranScreen.openKhatma(Navigator.of(context)),
            child: Text(notStarted ? l10n.khatmaStartNow : l10n.continueKhatma),
          ),
        ],
      ),
    );
  }
}

/// يُعلن [heightFor] ارتفاعاً ذاتياً لابنه، فيحسب [IntrinsicHeight] بطاقة الآية
/// بأقل ارتفاع تحتاجه، بينما تملأ البطاقة ما يُعطى لها.
class _HeightFloor extends SingleChildRenderObjectWidget {
  final double Function(double width) heightFor;

  const _HeightFloor({required this.heightFor, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightFloor(heightFor);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightFloor renderObject,
  ) => renderObject.heightFor = heightFor;
}

class _RenderHeightFloor extends RenderProxyBox {
  _RenderHeightFloor(this.heightFor);

  double Function(double width) heightFor;

  @override
  double computeMinIntrinsicHeight(double width) => heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => heightFor(width);

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;
}
