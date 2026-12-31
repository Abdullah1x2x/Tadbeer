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

    // Spend real time on the page before moving on.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 3100)),
    );
    final controller = tester
        .widget<PageView>(find.byType(PageView))
        .controller!;
    controller.jumpToPage(50);
    await tester.pump(const Duration(seconds: 1));
    await settleWrites(tester);

    expect(UserDataStore.instance.journey.pagesOn(DateTime.now()), 1);
    expect(UserDataStore.instance.readingPosition.page, 51);

    // Skimming saves the visible page without counting it.
    controller.jumpToPage(51);
    await tester.pump(const Duration(seconds: 2));
    await settleWrites(tester);
    expect(UserDataStore.instance.journey.pagesOn(DateTime.now()), 1);
    expect(UserDataStore.instance.readingPosition.page, 52);
  });

  testWidgets('the page on screen counts after a while without turning it', (
    tester,
  ) async {
    await tester.pumpWidget(host(const QuranScreen(initialPage: 50)));
    await tester.pump(const Duration(seconds: 39));
    expect(UserDataStore.instance.journey.pagesOn(DateTime.now()), 0);
    await tester.pump(const Duration(seconds: 2));
    expect(UserDataStore.instance.journey.pagesOn(DateTime.now()), 1);
    expect(
      UserDataStore.instance.journey.dailyPages.values.single,
      contains(50),
    );
  });

  testWidgets('a hidden reader does not count the page', (tester) async {
    await tester.pumpWidget(
      host(
        const TickerMode(enabled: false, child: QuranScreen(initialPage: 50)),
      ),
    );
    await tester.pump(const Duration(seconds: 41));
    expect(UserDataStore.instance.journey.pagesOn(DateTime.now()), 0);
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
}
