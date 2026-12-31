import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/features/quran/screens/quran_screen.dart';
import 'package:tadbeer/features/search/search_screen.dart';

void main() {
  late Directory tempDir;

  var clock = DateTime(2026, 5, 1, 9);
  setUpAll(() => QuranScreen.now = () => clock);
  tearDownAll(() => QuranScreen.now = DateTime.now);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_modes_test_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
    await QuranRepository.instance.init();
    await UserDataStore.instance.saveReadingPosition(
      page: 100,
      surahNumber: 5,
      ayahNumber: 1,
    );
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Widget host(Widget child) =>
      MaterialApp(theme: AppTheme.lightTheme, home: child);

  /// Lets the database writes that follow a counted page finish.
  /// Each write in the chain (count the page, save the position, move the
  /// khatma) is real I/O that resumes on the next pump.
  Future<void> settleWrites(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
  }

  testWidgets('a search result saves its verse before being counted', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const QuranScreen(targetSurahNumber: 2, targetAyahNumber: 255)),
    );
    await tester.pump(const Duration(seconds: 1));
    await settleWrites(tester);
    expect(UserDataStore.instance.readingPosition.page, 42);
    expect(UserDataStore.instance.readingPosition.ayahNumber, 255);
    expect(UserDataStore.instance.journey.totalPages, 0);
    expect(find.text('أكمل القراءة من هنا'), findsNothing);

    // Staying to read it makes it the reading place.
    await tester.pump(const Duration(seconds: 40));
    await settleWrites(tester);
    expect(UserDataStore.instance.readingPosition.page, 42);
  });

  testWidgets('a page counts when moving forward past it', (tester) async {
    // A phone: the default 800x600 test screen shows facing pages.
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const QuranScreen(initialPage: 50)));
    await tester.pump(const Duration(seconds: 1));

    // Long enough to read the page before moving on.
    clock = clock.add(const Duration(seconds: 15));
    final controller = tester
        .widget<PageView>(find.byType(PageView))
        .controller!;
    controller.jumpToPage(50);
    await tester.pump(const Duration(seconds: 1));
    await settleWrites(tester);

    expect(UserDataStore.instance.journey.pagesOn(clock), 1);
    expect(UserDataStore.instance.readingPosition.page, 51);

    // Skimming saves the visible page without counting it.
    controller.jumpToPage(51);
    await tester.pump(const Duration(seconds: 2));
    await settleWrites(tester);
    expect(UserDataStore.instance.journey.pagesOn(clock), 1);
    expect(UserDataStore.instance.readingPosition.page, 52);
  });

  testWidgets('the page on screen counts after a while without turning it', (
    tester,
  ) async {
    await tester.pumpWidget(host(const QuranScreen(initialPage: 50)));
    await tester.pump(const Duration(seconds: 39));
    expect(UserDataStore.instance.journey.pagesOn(clock), 0);
    await tester.pump(const Duration(seconds: 2));
    await settleWrites(tester);
    // The default 800x600 test screen shows facing pages: both are read.
    expect(UserDataStore.instance.journey.dailyPages.values.single, {49, 50});
  });

  testWidgets('a hidden reader does not count the page', (tester) async {
    await tester.pumpWidget(
      host(
        const TickerMode(enabled: false, child: QuranScreen(initialPage: 50)),
      ),
    );
    await tester.pump(const Duration(seconds: 41));
    expect(UserDataStore.instance.journey.pagesOn(clock), 0);
  });

  testWidgets('khatma pauses in background and exits to the regular page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = UserDataStore.instance;
    await tester.runAsync(() => store.startKhatma(30, startPage: 50));
    await tester.pumpWidget(host(const QuranScreen(khatma: true)));
    await tester.pump(const Duration(seconds: 2));
    expect(store.khatmaPage, 50);
    expect(store.readingPosition.page, 100);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 45));
    expect(store.journey.plan!.advanced, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 41));
    await settleWrites(tester);
    expect(store.journey.plan!.advanced, 1);
    expect(store.journey.totalPages, 1);
    expect(store.khatmaPage, 50);
    await tester.tap(find.byTooltip('العودة للمصحف العادي'));
    await tester.pumpAndSettle();
    expect(store.featureState('khatma_reader')['active'], isFalse);
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 99);
    expect(store.readingPosition.page, 100);
    expect(store.journey.plan!.advanced, 1);
  });

  testWidgets('searching from a khatma keeps its place and leaves it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = UserDataStore.instance;
    await tester.runAsync(() => store.startKhatma(30, startPage: 50));
    await tester.pumpWidget(host(const QuranScreen(khatma: true)));
    await tester.pump(const Duration(seconds: 2));
    await tester.tapAt(tester.getCenter(find.byType(PageView)));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('البحث'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final search = find.byType(SearchScreen);
    expect(search, findsOneWidget);
    Navigator.of(tester.element(search))
        .pop(QuranRepository.instance.getAyah(12, 4));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await settleWrites(tester);
    expect(find.byTooltip('العودة للمصحف العادي'), findsNothing);
    expect(store.readingPosition.surahNumber, 12);
    expect(store.khatmaPage, 50);
    // Staying on the result counts as general reading only.
    await tester.pump(const Duration(seconds: 41));
    await settleWrites(tester);
    expect(store.journey.totalPages, 1);
    expect(store.journey.plan!.advanced, 0);
  });

  group('turning khatma pages quickly', () {
    final store = UserDataStore.instance;
    PageController pager(WidgetTester tester) =>
        tester.widget<PageView>(find.byType(PageView)).controller!;

    const phone = Size(412, 915);
    const desktop = Size(1400, 900);

    Future<void> open(
      WidgetTester tester, {
      int from = 50,
      Size size = phone,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => store.startKhatma(30, startPage: from));
      await tester.pumpWidget(host(const QuranScreen(khatma: true)));
      await tester.pump(const Duration(seconds: 1));
    }

    /// Leaves the page on screen for [page] after [seconds] on it.
    Future<void> turn(WidgetTester tester, int page, {int seconds = 0}) async {
      clock = clock.add(Duration(seconds: seconds));
      pager(tester).jumpToPage(page - 1);
      await tester.pump(const Duration(milliseconds: 100));
    }

    Future<void> skim(WidgetTester tester) async {
      for (var page = 51; page <= 55; page++) {
        await turn(tester, page, seconds: 1);
      }
      await settleWrites(tester);
    }

    testWidgets('keeps the place until the reader settles, then asks', (
      tester,
    ) async {
      await open(tester);
      await skim(tester);
      expect(store.khatmaPage, 50);
      expect(find.text('قرأتها'), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      expect(store.khatmaPage, 55);
      expect(find.text('تجاوزت ٥ صفحات دون احتساب (٥٠–٥٤)'), findsOneWidget);
      expect(store.journey.plan!.advanced, 0);

      await tester.tap(find.text('قرأتها'));
      await settleWrites(tester);
      expect(find.text('قرأتها'), findsNothing);
      expect(store.journey.plan!.advanced, 5);
      expect(store.journey.plan!.currentPage, 55);
      expect(store.khatmaPage, 55);
    });

    testWidgets('returns to the first page passed, still in the khatma', (
      tester,
    ) async {
      await open(tester);
      await skim(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.text('ارجع إلى ٥٠'));
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      expect(pager(tester).page, 49);
      expect(store.khatmaPage, 50);
      expect(store.journey.plan!.advanced, 0);
      expect(store.readingPosition.page, 100);
      expect(find.byTooltip('العودة للمصحف العادي'), findsOneWidget);
    });

    testWidgets('an ignored question leaves and is not asked again', (
      tester,
    ) async {
      await open(tester);
      await skim(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('قرأتها'), findsOneWidget);
      await tester.pump(const Duration(seconds: 16));
      expect(find.text('قرأتها'), findsNothing);

      await turn(tester, 56, seconds: 20);
      await tester.pump(const Duration(seconds: 6));
      await settleWrites(tester);
      expect(find.text('قرأتها'), findsNothing);
      expect(store.journey.plan!.advanced, 1);
      expect(store.khatmaPage, 56);
    });

    testWidgets('a page needs 15 seconds, added up over visits', (
      tester,
    ) async {
      await open(tester);
      await turn(tester, 51, seconds: 10);
      await turn(tester, 50, seconds: 1);
      await turn(tester, 51, seconds: 6);
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      expect(store.journey.plan!.advanced, 1);
      expect(store.khatmaPage, 51);

      await turn(tester, 52, seconds: 13);
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      expect(store.journey.plan!.advanced, 1);
    });

    testWidgets('time in the background is not reading time', (tester) async {
      await open(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      clock = clock.add(const Duration(minutes: 5));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await turn(tester, 51, seconds: 2);
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      expect(store.journey.plan!.advanced, 0);
    });

    testWidgets('a short page needs less time', (tester) async {
      await open(tester, from: 1);
      await turn(tester, 2, seconds: 5);
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      expect(store.journey.plan!.advanced, 1);
    });

    /// Turns to the next pair of facing pages after [seconds] on this one,
    /// then stays long enough for the question to show.
    Future<void> turnSpread(WidgetTester tester, {required int seconds}) async {
      clock = clock.add(Duration(seconds: seconds));
      final controller = pager(tester);
      controller.jumpToPage(controller.page!.round() + 1);
      await tester.pump(const Duration(milliseconds: 600));
      await settleWrites(tester);
      await tester.pump(const Duration(seconds: 6));
    }

    Future<void> resize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    final question = find.textContaining('دون احتساب');

    testWidgets('facing pages count one by one', (tester) async {
      await open(tester, from: 51, size: desktop);
      await turnSpread(tester, seconds: 20);
      expect(store.journey.plan!.advanced, 1);
      expect(find.text('تجاوزت صفحة دون احتساب (٥٢)'), findsOneWidget);
      // The next pair, long enough for both.
      await turnSpread(tester, seconds: 30);
      expect(store.journey.plan!.advanced, 3);
      expect(question, findsNothing);
    });

    testWidgets('a page read before enlarging is not asked for again', (
      tester,
    ) async {
      await open(tester, from: 51);
      await turn(tester, 52, seconds: 15);
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      expect(store.journey.plan!.advanced, 1);

      await resize(tester, desktop);
      await turnSpread(tester, seconds: 15);
      expect(question, findsNothing);
      expect(store.journey.plan!.advanced, 2);
      expect(store.journey.plan!.currentPage, 53);
    });

    testWidgets('a page before the start needs no time', (tester) async {
      await open(tester, size: desktop);
      await turnSpread(tester, seconds: 15);
      expect(question, findsNothing);
      expect(store.journey.plan!.advanced, 1);
      expect(store.journey.plan!.currentPage, 51);
    });

    testWidgets('time on a page survives resizing both ways', (tester) async {
      await open(tester, from: 51);
      clock = clock.add(const Duration(seconds: 10));
      await resize(tester, desktop);
      // 5 seconds finish page 51, and 7 go to page 52.
      clock = clock.add(const Duration(seconds: 12));
      await resize(tester, phone);
      await turn(tester, 52);
      await turn(tester, 53, seconds: 8);
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      await tester.pump(const Duration(seconds: 6));
      expect(question, findsNothing);
      expect(store.journey.plan!.advanced, 2);
    });

    testWidgets('midnight starts a new portion and says the khatma is kept', (
      tester,
    ) async {
      clock = DateTime(2026, 5, 2, 23, 59, 30);
      await open(tester, from: 51);
      await turn(tester, 52, seconds: 15);
      await tester.pump(const Duration(seconds: 1));
      await settleWrites(tester);
      expect(find.text('الختمة ١ / ٥٥٤ · ورد اليوم ١ / ١٩'), findsOneWidget);

      // No page is counted at midnight: the bar still has to change.
      clock = DateTime(2026, 5, 3, 0, 0, 5);
      await tester.pump(const Duration(seconds: 30));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('الختمة ١ / ٥٥٤ · ورد اليوم ٠ / ١٩'), findsOneWidget);
      expect(
        find.text(
          'بدأ ورد يوم جديد. قرأت أمس صفحة. ختمتك محفوظة: ١\u00a0/\u00a0٥٥٤',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a new day is noticed on coming back to the app', (
      tester,
    ) async {
      clock = DateTime(2026, 5, 4, 22);
      await open(tester, from: 51);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      clock = DateTime(2026, 5, 7, 8);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      // Days later, nothing is said of yesterday.
      expect(
        find.text('بدأ ورد يوم جديد. ختمتك محفوظة: ٠\u00a0/\u00a0٥٥٤'),
        findsOneWidget,
      );
    });

    testWidgets('midnight tells what was missed and what today needs', (
      tester,
    ) async {
      // The plan starts on the real day, so the clock follows it.
      final start = DateTime.now();
      clock = DateTime(start.year, start.month, start.day, 23, 59, 30);
      await open(tester, from: 1);
      await tester.runAsync(() async {
        for (var page = 1; page <= 6; page++) {
          await store.recordPageRead(page, now: clock, khatma: true);
        }
      });
      clock = DateTime(start.year, start.month, start.day + 1, 0, 0, 5);
      await tester.pump(const Duration(seconds: 32));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('الختمة ٦ / ٦٠٤ · ورد اليوم ٠ / ٢١ · فائت ١٥'),
        findsOneWidget,
      );
      expect(
        find.text(
          'بدأ ورد يوم جديد. فاتتك ١٥ صفحة، ووردك اليوم ٢١ وتختم في موعدك. '
          'ختمتك محفوظة: ٦\u00a0/\u00a0٦٠٤',
        ),
        findsOneWidget,
      );
    });
  });
}
