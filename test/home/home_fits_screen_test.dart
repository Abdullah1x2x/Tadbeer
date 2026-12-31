import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/core/design_system/fit_screen.dart';
import 'package:tadbeer/core/design_system/futuristic_card.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/continue/last_activity.dart';
import 'package:tadbeer/features/daily/ayah_of_day_card.dart';
import 'package:tadbeer/features/home/home_screen.dart';
import 'package:tadbeer/features/prayer/prayer_times_screen.dart';
import 'package:tadbeer/features/journey/journey_screen.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/features/quran/qcf/qcf_ayah_text.dart';
import 'package:tadbeer/features/quran/qcf/qcf_page_body.dart';
import 'package:tadbeer/features/quran/screens/quran_screen.dart';

/// The Home page fits the screen without scrolling, and the Mushaf and
/// journey cards have separate tap targets.
void main() {
  late Directory tempDir;

  // A fixed day, so the ayahs of the day (and so the card's height) do not
  // change with the date the tests run on.
  final day = DateTime(2026, 11, 12);
  // The day whose longest ayah is the longest of all (60:4).
  final longestDay = DateTime(2026, 4, 28);

  setUpAll(() async {
    AyahOfTheDay.now = () => day;
    final plex = FontLoader('IBMPlexSansArabic')
      ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf'));
    // The ayah card measures its verses in the Quran fonts.
    final amiri = FontLoader('Amiri')
      ..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
    final scheherazade = FontLoader('ScheherazadeNew')
      ..addFont(rootBundle.load('assets/fonts/ScheherazadeNew-Regular.ttf'));
    final mushaf = FontLoader(QcfPageBody.digitalKhattFamily)
      ..addFont(rootBundle.load('assets/fonts/DigitalKhattV2.otf'));
    await Future.wait([
      plex.load(),
      amiri.load(),
      scheherazade.load(),
      mushaf.load(),
    ]);
    // With the Madinah Mushaf (the default) the card writes the day's
    // ayahs in its script; the layout loads here, outside any test's clock.
    await QuranRepository.instance.init();
    for (final ayah in [
      ...AyahOfTheDay.forDayAll(day),
      ...AyahOfTheDay.forDayAll(longestDay),
    ]) {
      await QcfGlyphs.prepare(ayah);
    }
  });

  tearDownAll(() => AyahOfTheDay.now = DateTime.now);

  /// Opens the store, with a commitment from two days ago when [busy], so
  /// the commitment card shows on Home.
  Future<void> openStore({bool busy = false}) async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_home_fits_');
    final file = File('${tempDir.path}/data.json');
    if (busy) {
      final at = DateTime.now().subtract(const Duration(days: 2));
      file.writeAsStringSync(
        jsonEncode({
          'tadbeer': [
            {
              'id': 't1',
              'surahNumber': 2,
              'ayahNumber': 255,
              'answers': {
                '1': 'الحي القيوم',
                '3':
                    'أقرأ آية الكرسي بعد كل صلاة، وأتذكر أن الله لا تأخذه '
                    'سنة ولا نوم، فأطمئن في كل أمر يقلقني مهما كان',
              },
              'createdAt': at.toIso8601String(),
              'updatedAt': at.toIso8601String(),
              'commitmentAt': at.toIso8601String(),
            },
          ],
        }),
      );
    }
    await UserDataStore.instance.init(file);
    await QuranRepository.instance.init();
    if (busy) {
      await LastActivityStore.record(
        ActivityKind.adhkar,
        ref: 'morning',
        title: 'morning',
      );
    }
  }

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<void> pumpHome(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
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
  }

  /// Checks that no ayah of the day is cut short on the Home card, in the
  /// flowing font or the Madinah glyphs: no text on the card is cut.
  void expectVerseWhole(WidgetTester tester) {
    final texts = find.descendant(
      of: find.byType(AyahOfTheDayCard),
      matching: find.byType(RichText),
    );
    expect(texts, findsWidgets);
    for (final paragraph in tester.renderObjectList<RenderParagraph>(texts)) {
      expect(paragraph.didExceedMaxLines, isFalse);
    }
  }

  /// How far the Home page runs past the screen, and so is scaled down to
  /// fit; 0 when it fits as it is. The page itself never scrolls.
  double extent(WidgetTester tester) {
    final fit = find.byType(FitScreen);
    final page = find
        .descendant(of: fit, matching: find.byType(ConstrainedBox))
        .first;
    return tester.getSize(page).height - tester.getSize(fit).height;
  }

  // Heights are the space Home gets above the app's floating bar.
  const screens = {
    'small phone': Size(360, 540),
    'compact phone': Size(360, 700),
    'phone': Size(393, 770),
    'large phone': Size(412, 830),
    'tablet': Size(800, 1180),
  };

  for (final busy in [false, true]) {
    for (final entry in screens.entries) {
      testWidgets('Home fits a ${entry.key} without scrolling'
          '${busy ? ', with a commitment and an activity' : ''}', (
        tester,
      ) async {
        await tester.runAsync(() => openStore(busy: busy));
        await pumpHome(tester, entry.value);
        expect(tester.takeException(), isNull);

        // With a commitment and an activity both showing, a shorter phone
        // shrinks a little rather than cut the day's longest ayah.
        if (!busy || entry.value.height >= 830) {
          expect(extent(tester), 0, reason: 'the page is not scaled down');
        }

        for (final label in [
          'وقفاتي',
          'الملاحظات',
          'روابط الآيات',
          'كتب وملازم',
        ]) {
          expect(find.text(label), findsNothing);
        }
        expect(
          tester.getRect(find.text('المصحف')).bottom,
          lessThanOrEqualTo(entry.value.height),
        );
        expect(find.byType(HomePrayerStrip), findsOneWidget);
        expect(find.byTooltip('اتجاه القبلة'), findsNothing);
        if (busy) {
          expect(find.text('أكمل من حيث توقفت · الأذكار'), findsOneWidget);
          expect(find.textContaining('أقرأ آية الكرسي'), findsOneWidget);
        }
        // The ayah card keeps room for its verse and actions, in one row.
        final card = tester.getSize(find.byType(AyahOfTheDayCard));
        expect(card.height, greaterThanOrEqualTo(170));
        expect(find.text('تدبّرها'), findsOneWidget);
        final wrap = find.descendant(
          of: find.byType(AyahOfTheDayCard),
          matching: find.byType(Wrap),
        );
        expect(tester.getSize(wrap).height, lessThan(60));
      });
    }
  }

  testWidgets('gaps adapt to height and the optional resume card', (
    tester,
  ) async {
    await tester.runAsync(() => openStore());
    Rect card(String text) => tester.getRect(
      find.ancestor(of: find.text(text), matching: find.byType(FuturisticCard)),
    );
    double gap() => card('رحلتي مع القرآن').top - card('المصحف').bottom;
    await pumpHome(tester, const Size(390, 560));
    final shortGap = gap();
    await pumpHome(tester, const Size(390, 790));
    final tallGap = gap();
    expect(tallGap, greaterThan(shortGap));
    final bottom = card('رحلتي مع القرآن').bottom;
    expect(790 - bottom, lessThan(tallGap));
    await tester.runAsync(
      () => LastActivityStore.record(
        ActivityKind.adhkar,
        ref: 'morning',
        title: 'morning',
      ),
    );
    await tester.pumpAndSettle();
    expect(gap(), lessThan(tallGap));
    final resume = tester.getRect(
      find.ancestor(
        of: find.text('أكمل من حيث توقفت · الأذكار'),
        matching: find.byType(Card),
      ),
    );
    expect(resume.bottom, closeTo(bottom, 3));
    expect(resume.top, closeTo(card('رحلتي مع القرآن').bottom, 1));
  });

  testWidgets('a very short screen shrinks rather than crush the cards', (
    tester,
  ) async {
    await tester.runAsync(() => openStore(busy: true));
    await pumpHome(tester, const Size(360, 520));
    expect(tester.takeException(), isNull);
    expect(extent(tester), greaterThan(0));
    expectVerseWhole(tester);
  });

  testWidgets('the longest ayah shrinks a small phone a little, never cut', (
    tester,
  ) async {
    AyahOfTheDay.now = () => longestDay;
    addTearDown(() => AyahOfTheDay.now = () => day);
    await tester.runAsync(() => openStore());
    await pumpHome(tester, const Size(360, 540));
    expect(tester.takeException(), isNull);
    expect(extent(tester), lessThan(540 * 0.1));
    expectVerseWhole(tester);
  });

  testWidgets('the card writes the ayah in the Madinah glyphs', (tester) async {
    await tester.runAsync(() => openStore());
    await pumpHome(tester, const Size(393, 770));
    final first = AyahOfTheDay.forDayAll(day).first;
    expect(find.text(QcfGlyphs.of(first)!.text), findsOneWidget);
    expect(extent(tester), 0);
    expectVerseWhole(tester);
  });

  testWidgets('the Mushaf card opens the Mushaf', (tester) async {
    await tester.runAsync(() => openStore());
    await pumpHome(tester, const Size(393, 770));
    await tester.tap(find.textContaining('سورة الفاتحة'));
    await tester.pumpAndSettle();
    expect(find.byType(QuranScreen), findsOneWidget);
    expect(find.byType(JourneyScreen), findsNothing);
  });

  testWidgets('the separate journey card opens my journey', (tester) async {
    await tester.runAsync(() => openStore());
    await pumpHome(tester, const Size(393, 770));
    final journey = find.text('رحلتي مع القرآن');
    final mushaf = find.text('المصحف');
    for (final card in [journey, mushaf]) {
      expect(
        find.ancestor(of: card, matching: find.byType(FuturisticCard)),
        findsOneWidget,
      );
    }
    Rect bounds(Finder label) => tester.getRect(
      find.ancestor(of: label, matching: find.byType(FuturisticCard)),
    );
    expect(bounds(journey).top, greaterThan(bounds(mushaf).bottom));
    await tester.tap(journey);
    await tester.pumpAndSettle();
    expect(find.byType(JourneyScreen), findsOneWidget);
    expect(find.byType(QuranScreen), findsNothing);
  });
}
