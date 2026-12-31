import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/app.dart';
import 'package:tadbeer/app/main_shell.dart';
import 'package:tadbeer/core/design_system/design_system.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/daily/ayah_of_day_card.dart';
import 'package:tadbeer/features/quran/screens/quran_page_view.dart';
import 'package:tadbeer/features/quran/screens/quran_screen.dart';
import 'package:tadbeer/features/search/search_screen.dart';
import 'package:tadbeer/features/notes/notes_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = UserDataStore.instance;
  late Directory dir;
  Future<void> load() =>
      store.init(File('${dir.path}/user.json'), '${dir.path}/reader.db');

  setUpAll(() async {
    AyahOfTheDay.now = () => DateTime(2026, 11, 12);
    await QuranRepository.instance.init();
  });
  tearDownAll(() => AyahOfTheDay.now = DateTime.now);
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('last_screen_');
    await load();
  });
  tearDown(() => dir.delete(recursive: true));

  Future<void> launch(WidgetTester tester, {ShellTab? initial}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MainShell(initialTab: initial),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> restart(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(load);
    await launch(tester);
  }

  double barOpacity(WidgetTester tester) => tester
      .widget<Opacity>(
        find
            .ancestor(
              of: find.byType(FloatingNavBar),
              matching: find.byType(Opacity),
            )
            .first,
      )
      .opacity;

  ShellTab selected(WidgetTester tester) =>
      ShellTab.values[tester
          .widget<FloatingNavBar>(find.byType(FloatingNavBar))
          .selectedIndex];

  for (final tab in ShellTab.values.where((t) => t != ShellTab.home)) {
    testWidgets('restores ${tab.name} from disk and remembers returning home', (
      tester,
    ) async {
      await launch(tester);
      expect(selected(tester), ShellTab.home);
      await tester.runAsync(() async {
        MainShell.selectTab(tester.element(find.byType(FloatingNavBar)), tab);
      });
      await tester.pumpAndSettle();
      await restart(tester);
      expect(selected(tester), tab);
      if (tab == ShellTab.quran) {
        expect(find.byType(QuranScreen), findsOneWidget);
      }
      await tester.runAsync(() async {
        await tester.binding.handlePopRoute();
      });
      await tester.pumpAndSettle();
      await restart(tester);
      expect(selected(tester), ShellTab.home);
    });
  }

  testWidgets('closing Notes from More restores only More', (tester) async {
    await launch(tester);
    await tester.runAsync(() => tester.tap(find.byTooltip('المزيد')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الملاحظات'));
    await tester.pumpAndSettle();
    expect(find.byType(NotesScreen), findsOneWidget);
    await restart(tester);
    expect(selected(tester), ShellTab.more);
    expect(find.byType(NotesScreen), findsNothing);
  });

  testWidgets('unknown destination falls back to Home', (tester) async {
    await tester.runAsync(
      () => store.saveFeatureState('last_screen', {'tab': 'old'}),
    );
    await launch(tester);
    expect(selected(tester), ShellTab.home);
  });

  testWidgets('an explicit launch overrides the saved tab', (tester) async {
    await tester.runAsync(
      () => store.saveFeatureState('last_screen', {'tab': 'more'}),
    );
    await launch(tester, initial: ShellTab.duas);
    expect(selected(tester), ShellTab.duas);
  });

  testWidgets('an active khatma reopens independently of the saved tab', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await store.startKhatma(30, startPage: 42);
      await store.saveReader(true, {
        'active': true,
        'page': 45,
        'offset': 22.0,
      });
      await load();
    });
    await launch(tester);
    expect(find.byTooltip('العودة للمصحف العادي'), findsOneWidget);
    expect(store.khatmaPage, 45);
    expect(store.readingPosition.page, 1);
    expect(store.journey.plan!.advanced, 0);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(store.featureState('khatma_reader')['active'], isFalse);
    expect(selected(tester), ShellTab.home);
  });

  group('leaving the khatma returns to the Mushaf tab', () {
    const exit = 'العودة للمصحف العادي';

    /// Opens the khatma over a shell whose Mushaf tab hides its controls.
    Future<void> openKhatma(WidgetTester tester, {bool visited = true}) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await store.saveReadingPosition(
          page: 100,
          surahNumber: 4,
          ayahNumber: 141,
        );
        // One page a day, so a single page finishes the portion.
        await store.startKhatma(604, startPage: 50);
      });
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: appNavigatorKey,
          theme: AppTheme.lightTheme,
          home: MainShell(initialTab: visited ? ShellTab.quran : ShellTab.home),
        ),
      );
      await tester.pumpAndSettle();
      if (visited) {
        await tester.tapAt(tester.getCenter(find.byType(PageView)));
        await tester.pumpAndSettle();
        expect(barOpacity(tester), 0);
      }
      unawaited(QuranScreen.openKhatma(appNavigatorKey.currentState!));
      await tester.pumpAndSettle();
      expect(find.byTooltip(exit), findsOneWidget);
    }

    void expectTab(WidgetTester tester, int page) {
      expect(find.byTooltip(exit), findsNothing);
      expect(find.byType(QuranScreen), findsOneWidget);
      expect(selected(tester), ShellTab.quran);
      expect(barOpacity(tester), 1);
      expect(
        tester.widget<PageView>(find.byType(PageView)).controller!.page,
        page - 1,
      );
      expect(store.readingPosition.page, page);
      expect(store.featureState('khatma_reader')['active'], isFalse);
      expect(store.featureState('normal_reader')['active'], isNot(true));
      expect(store.khatmaPage, 50);
    }

    for (final visited in [true, false]) {
      testWidgets('with the close button (tab visited: $visited)', (
        tester,
      ) async {
        await openKhatma(tester, visited: visited);
        await tester.tap(find.byTooltip(exit));
        await tester.pumpAndSettle();
        expectTab(tester, 100);
      });
    }

    testWidgets('with a search result; a cancelled search stays', (
      tester,
    ) async {
      await openKhatma(tester);
      await tester.tapAt(tester.getCenter(find.byType(PageView)));
      await tester.pumpAndSettle();
      Future<NavigatorState> search() async {
        await tester.tap(find.byTooltip('البحث'));
        await tester.pumpAndSettle();
        return Navigator.of(tester.element(find.byType(SearchScreen)));
      }

      (await search()).pop();
      await tester.pumpAndSettle();
      expect(find.byTooltip(exit), findsOneWidget);
      expect(store.readingPosition.page, 100);

      final ayah = QuranRepository.instance.getAyah(12, 4)!;
      (await search()).pop(ayah);
      await tester.pumpAndSettle();
      expectTab(tester, store.readingPosition.page);
      expect(store.readingPosition.surahNumber, 12);
      expect(store.readingPosition.ayahNumber, 4);
      expect(
        tester
            .widgetList<QuranPageView>(find.byType(QuranPageView))
            .any((p) => p.selectedAyah?.id == ayah.id),
        isTrue,
      );
    });

    testWidgets('with the button shown when the portion is done', (
      tester,
    ) async {
      await openKhatma(tester);
      await tester.pump(const Duration(seconds: 41));
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text('أتممت ورد اليوم'), findsOneWidget);
      // The reader is not taken out of the khatma on their own.
      expect(find.byTooltip(exit), findsOneWidget);
      await tester.tap(find.text('العودة للمصحف'));
      await tester.pumpAndSettle();
      expectTab(tester, 100);
      expect(store.journey.plan!.advanced, 1);
      expect(find.text('أتممت ورد اليوم'), findsNothing);
    });
  });
}
