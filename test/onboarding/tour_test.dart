import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/app/app.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/more/more_screen.dart';
import 'package:tadbeer/features/onboarding/tour/home_walkthrough.dart';
import 'package:tadbeer/features/onboarding/tour/scene_story.dart';
import 'package:tadbeer/features/onboarding/tour/section_guide.dart';
import 'package:tadbeer/features/onboarding/tour/tour_scenes.dart';
import 'package:tadbeer/features/onboarding/tour/tour_screen.dart';
import 'package:tadbeer/features/prayer/prayer_times_screen.dart';
import 'package:tadbeer/features/reminders/reminders_screen.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_tour_test_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
    await QuranRepository.instance.init();
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  /// Steps the clock frame by frame; the scenes repeat, so nothing settles.
  Future<void> advance(WidgetTester tester, [int frames = 10]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Lets real file I/O (saving what was seen) finish.
  Future<void> io(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
  }

  Widget host(Widget child, {bool dark = false, bool lessMotion = false}) {
    return AppLocalizationScope(
      currentLanguage: AppLanguage.arabic,
      strings: AppStrings(AppLanguage.arabic),
      onLanguageChanged: (_) {},
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 860),
          disableAnimations: lessMotion,
        ),
        child: MaterialApp(
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          home: child,
        ),
      ),
    );
  }

  final scenes = <String, Widget Function(double)>{
    'mushaf': (t) => MushafScene(t: t),
    'mushaf centre': (t) => MushafScene(t: t, pickCenter: true),
    'reflect': (t) => ReflectScene(t: t),
    'reflect answer': (t) => ReflectScene(t: t, answer: true),
    'reflections list': (t) => ReflectionsListScene(t: t),
    'create link': (t) => CreateLinkScene(t: t),
    'add verses': (t) => AddVersesScene(t: t),
    'whole network': (t) => WholeNetworkScene(t: t),
    'tasbeeh': (t) => TasbeehScene(t: t),
    'duas': (t) => DuasScene(t: t),
    'memorize': (t) => MemorizeScene(t: t),
    'notes': (t) => NotesScene(t: t),
    'books': (t) => BooksScene(t: t),
    'pathway days': (t) => PathwayDaysScene(t: t),
    'today ayah': (t) => TodayAyahScene(t: t),
    'listen': (t) => ListenScene(t: t),
    'journey': (t) => JourneyScene(t: t),
    'companion': (t) => CompanionScene(t: t),
  };

  for (final entry in scenes.entries) {
    testWidgets('${entry.key} scene draws through its whole story', (
      tester,
    ) async {
      for (final dark in [false, true]) {
        for (final t in [0.0, 0.2, 0.45, 0.65, 0.85, 1.0]) {
          await tester.pumpWidget(
            host(
              Scaffold(body: Center(child: entry.value(t))),
              dark: dark,
            ),
          );
          expect(tester.takeException(), isNull, reason: 't=$t dark=$dark');
        }
      }
    });
  }

  testWidgets('the tour covers the new features and remembers it was seen', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(TourScreen(next: (_) => const Scaffold(body: Text('home')))),
    );
    await advance(tester);
    expect(find.textContaining('أَنزَلْنَٰهُ'), findsOneWidget);
    final l10n = AppStrings(AppLanguage.arabic);
    for (final body in [
      l10n.tour2Body,
      l10n.tour3Body,
      l10n.tour4Body,
      l10n.guideMemorizationBody,
      l10n.tourPrayerBody,
      l10n.tourAlertsBody,
      l10n.guideTasbeehBody,
      l10n.tour5Body,
    ]) {
      await tester.tap(find.text(l10n.tourNext));
      await advance(tester);
      expect(find.text(body), findsOneWidget);
    }
    expect(find.text('رفيقك في رحلتك مع القرآن'), findsOneWidget);
    await tester.tap(find.text('ابدأ رحلتك'));
    await io(tester);
    await advance(tester);
    expect(find.text('home'), findsOneWidget);
    expect(TourScreen.seen, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('both tours keep their descriptions visible in wide windows', (
    tester,
  ) async {
    final l10n = AppStrings(AppLanguage.arabic);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext context;

    void expectVisible(String description) {
      final viewport = tester.getRect(find.byType(PageView).last);
      final text = tester.getRect(find.text(description));
      expect(text.top, greaterThanOrEqualTo(viewport.top));
      expect(text.bottom, lessThanOrEqualTo(viewport.bottom));
    }

    tester.view.physicalSize = const Size(1920, 1080);
    await tester.pumpWidget(
      host(
        Builder(
          builder: (current) {
            context = current;
            return const TourScreen();
          },
        ),
      ),
    );
    await advance(tester);
    expectVisible(l10n.tour1Body);
    tester.view.physicalSize = const Size(1280, 720);
    await advance(tester);
    expectVisible(l10n.tour1Body);

    unawaited(WhatsNewTour.showLatest(context));
    await io(tester);
    await advance(tester);
    expectVisible(l10n.whatsNewPrayerBody);
    tester.view.physicalSize = const Size(1920, 1080);
    await advance(tester);
    expectVisible(l10n.whatsNewPrayerBody);
  });

  testWidgets('existing users see updates once and can replay them from More', (
    tester,
  ) async {
    final l10n = AppStrings(AppLanguage.arabic);
    final store = UserDataStore.instance;
    await tester.runAsync(() async {
      await store.updateSettings(
        store.settings.copyWith(
          themeChosen: true,
          hideTadbeerIntroPermanently: true,
          userName: 'أحمد',
        ),
      );
      await store.saveFeatureState('home_walkthrough', {'seen': true});
    });
    SectionGuide.debugAutoShowOverride = true;
    addTearDown(() => SectionGuide.debugAutoShowOverride = null);

    await tester.pumpWidget(const TadbeerApp());
    await io(tester);
    await advance(tester);
    expect(find.text(l10n.whatsNewTitle), findsOneWidget);
    expect(find.text(l10n.whatsNewPrayerBody), findsOneWidget);
    await tester.tap(find.text(l10n.tourSkip));
    await advance(tester);
    expect(find.text(l10n.whatsNewTitle), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const TadbeerApp());
    await io(tester);
    await advance(tester);
    expect(find.text(l10n.whatsNewTitle), findsNothing);
    expect(store.settings.userName, 'أحمد');

    await tester.tap(find.byTooltip(l10n.more));
    await advance(tester);
    final replay = find.text(l10n.whatsNewTitle);
    await tester.scrollUntilVisible(
      replay,
      220,
      scrollable: find.byType(Scrollable),
    );
    await advance(tester);
    await tester.tap(replay);
    await advance(tester);
    expect(find.text(l10n.whatsNewPrayerBody), findsOneWidget);

    await tester.tap(find.text(l10n.tourNext));
    await advance(tester);
    expect(find.text(l10n.whatsNewSalawatBody), findsOneWidget);
    await tester.tap(find.text(l10n.whatsNewOpenSalawat));
    await advance(tester);
    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(
      tester
          .widget<RemindersScreen>(find.byType(RemindersScreen))
          .showNotifications,
      isTrue,
    );
  });

  testWidgets('the home walkthrough lights each target, then ends', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Column(
          children: [
            SizedBox(key: HomeWalkthrough.searchBar, height: 40),
            SizedBox(key: HomeWalkthrough.prayerCard, height: 40),
            SizedBox(key: HomeWalkthrough.ayahCard, height: 200),
            SizedBox(key: HomeWalkthrough.quranCard, height: 80),
            const Spacer(),
            SizedBox(key: HomeWalkthrough.homeTab, height: 40),
            SizedBox(key: HomeWalkthrough.moreTab, height: 40),
          ],
        ),
      ),
    );
    final context = tester.element(find.byType(Column).first);
    expect(HomeWalkthrough.seen, isFalse);
    // Pushing the route needs the save first; the route stays open.
    HomeWalkthrough.show(context).ignore();
    final l10n = context.l10n;
    for (
      var i = 0;
      i < 200 && find.text(l10n.walkAyahTitle).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await advance(tester);
    expect(HomeWalkthrough.seen, isTrue);

    expect(find.text(l10n.walkAyahTitle), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.text(l10n.tourNext));
      await advance(tester);
      if (i == 2) expect(find.text(l10n.tourPrayerBody), findsOneWidget);
    }
    expect(find.text(l10n.walkTipTitle), findsOneWidget);
    expect(find.text(l10n.tourSkip), findsNothing);

    await tester.tap(find.text(l10n.tourGotIt));
    await advance(tester);
    expect(find.text(l10n.walkTipTitle), findsNothing);
  });

  testWidgets('with less motion a scene shows its ending at once', (
    tester,
  ) async {
    late double seenT;
    await tester.pumpWidget(
      host(
        Scaffold(
          body: SceneStory(
            builder: (context, t) {
              seenT = t;
              return const SizedBox();
            },
          ),
        ),
        lessMotion: true,
      ),
    );
    expect(seenT, 1);
  });

  testWidgets('More opens both reminders guides independently on first visit', (
    tester,
  ) async {
    const language = AppLanguage.arabic;
    final l10n = AppStrings(language);
    SectionGuide.debugAutoShowOverride = true;
    addTearDown(() => SectionGuide.debugAutoShowOverride = null);

    await tester.pumpWidget(host(const MoreScreen()));
    final reminders = find.text(l10n.reminderCenterTitle);
    final books = find.text(l10n.booksAndBooklets);
    await tester.ensureVisible(reminders);
    await tester.pump();

    expect(tester.getTopLeft(reminders).dy, tester.getTopLeft(books).dy);
    expect(tester.getTopLeft(reminders).dx, isNot(tester.getTopLeft(books).dx));

    await tester.tap(reminders);
    await advance(tester);
    await io(tester);
    await advance(tester);
    expect(find.text(l10n.guideAlarmsBody), findsOneWidget);
    expect(SectionGuide.seen(GuideTopic.alarms), isTrue);
    expect(SectionGuide.seen(GuideTopic.reminders), isFalse);
    await tester.tap(find.text(l10n.tourGotIt));
    await advance(tester);

    await tester.tap(find.text(l10n.notificationReminders));
    await advance(tester);
    await io(tester);
    await advance(tester);
    expect(find.text(l10n.guideRemindersBody), findsOneWidget);
    expect(SectionGuide.seen(GuideTopic.reminders), isTrue);
    await tester.tap(find.text(l10n.tourGotIt));
    await advance(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<bool>),
        matching: find.text(l10n.reminders),
      ),
    );
    await advance(tester);
    await tester.tap(find.text(l10n.notificationReminders));
    await advance(tester);
    expect(find.text(l10n.guideAlarmsBody), findsNothing);
    expect(find.text(l10n.guideRemindersBody), findsNothing);
  });

  testWidgets('prayer times explains the page on first visit and on demand', (
    tester,
  ) async {
    final l10n = AppStrings(AppLanguage.arabic);
    SectionGuide.debugAutoShowOverride = true;
    addTearDown(() => SectionGuide.debugAutoShowOverride = null);

    await tester.pumpWidget(host(const PrayerTimesScreen()));
    await io(tester);
    await advance(tester);
    expect(find.text(l10n.guidePrayerLocation), findsOneWidget);
    expect(SectionGuide.seen(GuideTopic.prayerTimes), isTrue);
    await tester.tap(find.text(l10n.tourNext));
    await advance(tester);
    expect(find.text(l10n.guidePrayerAdjustment), findsOneWidget);
    await tester.tap(find.text(l10n.tourNext));
    await advance(tester);
    expect(find.text(l10n.guidePrayerAdvanced), findsOneWidget);
    await tester.tap(find.text(l10n.tourGotIt));
    await advance(tester);

    await tester.pumpWidget(host(const SizedBox.shrink()));
    await tester.pumpWidget(host(const PrayerTimesScreen()));
    await advance(tester);
    expect(find.text(l10n.guidePrayerLocation), findsNothing);
    await tester.tap(find.byTooltip(l10n.guideButton));
    await io(tester);
    await advance(tester);
    expect(find.text(l10n.guidePrayerLocation), findsOneWidget);
  });

  testWidgets('the links guide tells its story in three steps', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      host(
        Scaffold(
          body: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    unawaited(SectionGuide.show(context, GuideTopic.ayahLinks));
    await io(tester);
    await advance(tester);
    expect(find.text('موضوع يجمع الآيات'), findsOneWidget);
    expect(find.text('الخطوة ١ من ٣'), findsOneWidget);
    expect(SectionGuide.seen(GuideTopic.ayahLinks), isTrue);
    await tester.tap(find.text('التالي'));
    await advance(tester);
    expect(find.text('معية الله وتأييده لأهل الصبر'), findsOneWidget);
    expect(find.textContaining('بِٱلصَّبْرِ'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await advance(tester);
    await tester.tap(find.text('فهمت'));
    await advance(tester);
    expect(find.text('موضوع يجمع الآيات'), findsNothing);

    await tester.runAsync(SectionGuide.resetAll);
    expect(SectionGuide.seen(GuideTopic.ayahLinks), isFalse);
  });
}
