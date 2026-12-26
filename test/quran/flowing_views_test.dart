// ignore_for_file: close_sinks
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/core/design_system/app_icons.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/models/user_settings_model.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/audio/audio_bar.dart';
import 'package:tadbeer/features/audio/audio_downloads.dart';
import 'package:tadbeer/features/audio/quran_audio.dart';
import 'package:tadbeer/features/quran/qcf/qcf_ayah_text.dart';
import 'package:tadbeer/features/quran/qcf/qcf_layout.dart';
import 'package:tadbeer/features/quran/screens/quran_page_view.dart';
import 'package:tadbeer/features/quran/screens/quran_screen.dart';

class _FakeEngine implements AudioEngine {
  final _index = StreamController<int?>.broadcast(sync: true);
  final _playing = StreamController<bool>.broadcast(sync: true);

  @override
  bool get idle => false;
  @override
  Stream<int?> get index => _index.stream;
  @override
  Stream<bool> get playing => _playing.stream;
  @override
  Stream<bool> get loading => const Stream.empty();
  @override
  Stream<void> get completed => const Stream.empty();
  @override
  Stream<Object> get errors => const Stream.empty();
  @override
  Future<void> load(List<AudioTrack> tracks, {int start = 0}) async =>
      _index.add(start);
  @override
  Future<void> play() async => _playing.add(true);
  @override
  Future<void> pause() async => _playing.add(false);
  @override
  Future<void> seekTo(int index) async => _index.add(index);
  @override
  Future<void> stop() async => _playing.add(false);
}

void main() {
  late Directory tempDir;
  final repo = QuranRepository.instance;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await repo.init();
    await QcfLayout.instance.init();
    for (final (family, file) in [
      ('DigitalKhatt', 'DigitalKhattV2.otf'),
      ('ScheherazadeNew', 'ScheherazadeNew-Regular.ttf'),
      ('Amiri', 'Amiri-Regular.ttf'),
    ]) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/fonts/$file'));
      await loader.load();
    }
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_flowing_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<void> choose(
    WidgetTester tester,
    MushafStyle style, [
    QuranFontFamilyOption font = QuranFontFamilyOption.scheherazade,
  ]) => tester.runAsync(
    () => UserDataStore.instance.updateSettings(
      UserDataStore.instance.settings.copyWith(
        mushafStyle: style,
        quranFontFamily: font,
        hideTadbeerIntroPermanently: true,
      ),
    ),
  );

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(412, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: MaterialApp(theme: AppTheme.lightTheme, home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The drawn paragraphs that hold ayahs, as (text, families).
  List<(String, Set<String?>)> paragraphs(WidgetTester tester) => [
    for (final p in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    ))
      if (p.text.toPlainText().length > 25)
        (
          p.text.toPlainText(includeSemanticsLabels: false),
          () {
            final families = <String?>{};
            p.text.visitChildren((s) {
              if (s is TextSpan && (s.text ?? '').trim().isNotEmpty) {
                families.add(s.style?.fontFamily);
              }
              return true;
            });
            return families;
          }(),
        ),
  ];

  test('the ayah view and the Madinah font survive saving', () {
    const settings = UserSettings(
      mushafStyle: MushafStyle.ayahs,
      quranFontFamily: QuranFontFamilyOption.madinah,
    );
    final restored = UserSettings.fromJson(settings.toJson());
    expect(restored.mushafStyle, MushafStyle.ayahs);
    expect(restored.quranFontFamily, QuranFontFamilyOption.madinah);
    expect(restored.usesMadinahScript, isTrue);
    // Tanzil text is never drawn in Digital Khatt: its pause marks come apart.
    expect(restored.quranFontFamilyName, 'ScheherazadeNew');
  });

  test('the Madinah font is the default, without changing a font in use', () {
    expect(const UserSettings().quranFontFamily, QuranFontFamilyOption.madinah);
    QuranFontFamilyOption load(Map<String, dynamic> json) =>
        UserSettings.fromJson(json).quranFontFamily;
    // Saved before: Scheherazade was written without being chosen.
    final old = {'quranFontFamily': 'scheherazade', 'mushafStyle': 'madinah'};
    expect(load(old), QuranFontFamilyOption.madinah);
    expect(
      load({...old, 'mushafStyle': 'text'}),
      QuranFontFamilyOption.scheherazade,
    );
    expect(
      load({...old, 'quranFontFamily': 'lateef'}),
      QuranFontFamilyOption.lateef,
    );
    // Chosen since: kept in every view.
    const chosen = UserSettings(
      quranFontFamily: QuranFontFamilyOption.scheherazade,
    );
    expect(load(chosen.toJson()), QuranFontFamilyOption.scheherazade);
  });

  testWidgets('the Madinah font flows with the text of the Madinah pages', (
    tester,
  ) async {
    await choose(tester, MushafStyle.text, QuranFontFamilyOption.madinah);
    await pump(tester, const Scaffold(body: QuranPageView(pageNumber: 3)));
    final drawn = paragraphs(tester);
    expect(drawn, hasLength(1));
    final (text, families) = drawn.single;
    expect(families, {'DigitalKhatt'});
    for (final ayah in repo.getPage(3).ayahs) {
      final glyphs = QcfGlyphs.of(ayah)!;
      expect(text, contains(glyphs.words));
      expect(text, contains(glyphs.endMark));
    }
    expect(tester.takeException(), isNull);
  });

  for (final font in [
    QuranFontFamilyOption.scheherazade,
    QuranFontFamilyOption.madinah,
  ]) {
    testWidgets('ayah by ayah gives each its own lines in ${font.name}', (
      tester,
    ) async {
      await choose(tester, MushafStyle.ayahs, font);
      await pump(tester, const Scaffold(body: QuranPageView(pageNumber: 3)));
      expect(paragraphs(tester), hasLength(repo.getPage(3).ayahs.length));
      expect(tester.takeException(), isNull);
    });
  }

  group('recitation in the reader', () {
    late QuranAudio before;
    late QuranAudio audio;

    setUp(() {
      before = QuranAudio.instance;
      AudioDownloads.instance = AudioDownloads.at(
        Directory('${tempDir.path}/recitations'),
        (_, _) async {},
      );
      QuranAudio.instance = audio = QuranAudio.withEngine(_FakeEngine());
    });
    tearDown(() => QuranAudio.instance = before);

    /// Runs [action] on the test clock, so its timers follow the pumps.
    Future<void> act(
      WidgetTester tester,
      Future<void> Function() action,
    ) async {
      unawaited(action());
      for (var i = 0; i < 5; i++) {
        // The downloads folder is read with real file access.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
    }

    double barOpacity(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byType(AudioBar),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;

    double toolsOpacity(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(
          find
              .descendant(
                of: find.byType(SafeArea),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;

    testWidgets('the bar shows by itself on start, then leaves', (
      tester,
    ) async {
      await choose(tester, MushafStyle.text);
      await pump(tester, const QuranScreen(initialPage: 3));
      expect(barOpacity(tester), 0);

      await act(tester, () => audio.playFrom(repo.getAyah(2, 6)!));
      await tester.pump();
      expect(barOpacity(tester), 1);
      expect(toolsOpacity(tester), 0);

      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(barOpacity(tester), 0);

      // The next ayah of the same recitation does not bring it back.
      await act(tester, audio.next);
      await tester.pump();
      expect(audio.current!.ayahNumber, 7);
      expect(barOpacity(tester), 0);

      // Pausing keeps it, and resuming lets it leave again.
      await act(tester, audio.toggle);
      await tester.pump(const Duration(seconds: 10));
      expect(barOpacity(tester), 1);
      await act(tester, audio.toggle);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(barOpacity(tester), 0);

      await act(tester, audio.stop);
      await tester.pump();
      expect(barOpacity(tester), 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the headphones offer the whole surah', (tester) async {
      await choose(tester, MushafStyle.text);
      await pump(tester, const QuranScreen(initialPage: 3));
      final button = find.byIcon(AppIcons.headphones);
      if (toolsOpacity(tester) == 0) {
        await tester.tapAt(const Offset(206, 430));
        await tester.pumpAndSettle();
      }
      await act(tester, () => tester.tap(button.first));
      await tester.pumpAndSettle();
      expect(find.text('تنزيل السورة ثم استماع'), findsOneWidget);
      expect(audio.current, isNull);
      await act(tester, () => tester.tap(find.text('استماع من الإنترنت')));
      // The bar's loading ring never settles with this engine.
      await tester.pump(const Duration(seconds: 1));
      expect(audio.current?.id, repo.getPage(3).ayahs.first.id);
      expect(audio.continuous, isTrue);
      await act(tester, audio.stop);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the ayah view follows the recited ayah down the page', (
      tester,
    ) async {
      await choose(tester, MushafStyle.ayahs);
      await pump(tester, const QuranScreen(initialPage: 3));
      final last = repo.getPage(3).ayahs.last;
      final text = find.textContaining(
        last.text.split(' ').take(3).join(' '),
        findRichText: true,
      );
      expect(tester.getTopLeft(text.first).dy, greaterThan(860));

      await act(tester, () => audio.playFrom(last));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(text.first).dy, lessThan(860));
      await act(tester, audio.stop);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
