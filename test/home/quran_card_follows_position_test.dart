import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/home/home_screen.dart';
import 'package:tadbeer/features/journey/journey_screen.dart';
import 'package:tadbeer/features/quran/screens/quran_screen.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    final plex = FontLoader('IBMPlexSansArabic')
      ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf'));
    await plex.load();
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_home_card_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
    await QuranRepository.instance.init();
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  testWidgets('the Mushaf card follows the reading position', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('صفحة ١'), findsWidgets);

    await tester.runAsync(
      () => UserDataStore.instance.saveReadingPosition(
        page: 300,
        surahNumber: 16,
        ayahNumber: 90,
      ),
    );
    await tester.pump();
    expect(find.textContaining('صفحة ٣٠٠'), findsOneWidget);
  });

  testWidgets('the Mushaf card offers to start until something is read', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ابدأ الآن'), findsOneWidget);
    expect(find.text('استئناف القراءة'), findsNothing);

    // Reading a page saves the position after counting it.
    await tester.runAsync(() async {
      await UserDataStore.instance.recordPageRead(1);
      await UserDataStore.instance.saveReadingPosition(
        page: 2,
        surahNumber: 2,
        ayahNumber: 1,
      );
    });
    await tester.pump();
    expect(find.text('استئناف القراءة'), findsOneWidget);
    expect(find.text('ابدأ الآن'), findsNothing);
  });

  testWidgets('a khatma is continued from Home, in place of the Mushaf card', (
    tester,
  ) async {
    final store = UserDataStore.instance;
    // The narrowest phone: the button and the place both have to fit.
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await store.saveReadingPosition(
        page: 300,
        surahNumber: 18,
        ayahNumber: 54,
      );
      await store.recordPageRead(299);
      await store.startKhatma(604, startPage: 42);
    });
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    // One reading card: the khatma takes the place of the Mushaf card.
    expect(find.text('استئناف القراءة'), findsNothing);
    expect(find.textContaining('صفحة ٣٠٠'), findsNothing);
    expect(find.text('ختمتي · البقرة، ص ٤٢'), findsOneWidget);
    expect(find.text('ورد اليوم ٠ / ١'), findsOneWidget);
    expect(find.text('ابدأ الآن'), findsOneWidget);

    await tester.runAsync(() => store.recordPageRead(42, khatma: true));
    await tester.runAsync(() => store.saveReader(true, {'page': 43}));
    await tester.pump();
    expect(find.text('أتممت ورد اليوم'), findsOneWidget);
    await tester.tap(find.text('استكمال'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<QuranScreen>(find.byType(QuranScreen)).khatma, isTrue);
    expect(find.byType(JourneyScreen), findsNothing);

    // The card shows the place reached once the reader is closed.
    await tester.runAsync(() => store.saveReader(true, {'page': 45}));
    Navigator.of(tester.element(find.byType(QuranScreen))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ختمتي · البقرة، ص ٤٥'), findsOneWidget);

    await tester.tap(find.text('ختمتي · البقرة، ص ٤٥'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(JourneyScreen), findsOneWidget);

    // Without a khatma the Mushaf card is back.
    Navigator.of(tester.element(find.byType(JourneyScreen))).pop();
    await tester.runAsync(store.cancelKhatma);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('استئناف القراءة'), findsOneWidget);
    expect(find.textContaining('صفحة ٣٠٠'), findsOneWidget);
    expect(find.text('استكمال'), findsNothing);
  });

  test('starting a plan does not reset the regular reading label', () async {
    final store = UserDataStore.instance;
    await store.recordPageRead(1);
    expect(store.readingNotStarted, isFalse);
    await store.startKhatma(30, startPage: 50);
    expect(store.readingNotStarted, isFalse);
    await store.recordPageRead(50);
    expect(store.readingNotStarted, isFalse);
  });
}
