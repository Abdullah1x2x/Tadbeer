// ignore_for_file: close_sinks
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/audio/audio_bar.dart';
import 'package:tadbeer/features/audio/audio_downloads.dart';
import 'package:tadbeer/features/audio/listen_choice.dart';
import 'package:tadbeer/features/audio/quran_audio.dart';

class _FakeEngine implements AudioEngine {
  List<Uri> loaded = const [];

  @override
  bool get idle => false;
  @override
  Stream<int?> get index => const Stream.empty();
  @override
  Stream<bool> get playing => const Stream.empty();
  @override
  Stream<bool> get loading => const Stream.empty();
  @override
  Stream<void> get completed => const Stream.empty();
  @override
  Stream<Object> get errors => const Stream.empty();
  @override
  Future<void> load(List<AudioTrack> tracks, {int start = 0}) async =>
      loaded = [for (final t in tracks) t.uri];
  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> seekTo(int index) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  late Directory tempDir;
  late QuranAudio before;
  late QuranAudio audio;
  late AudioDownloads downloads;
  late _FakeEngine engine;
  late List<Uri> fetched;
  late bool offline;

  /// When set, downloads wait for it.
  Completer<void>? gate;
  final repo = QuranRepository.instance;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await repo.init();
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_listen_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
    fetched = [];
    offline = false;
    gate = null;
    AudioDownloads.instance = downloads = AudioDownloads.at(
      Directory('${tempDir.path}/recitations'),
      (url, to) async {
        if (offline) throw const SocketException('offline');
        fetched.add(url);
        await gate?.future;
        await to.writeAsBytes([1, 2, 3]);
      },
    );
    before = QuranAudio.instance;
    QuranAudio.instance = audio = QuranAudio.withEngine(engine = _FakeEngine());
  });

  tearDown(() {
    QuranAudio.instance = before;
    QuranAudio.onPlayerMissing = null;
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  /// Lets real file work and the test clock move together.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  late BuildContext host;
  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    AppLocalizationScope(
      currentLanguage: AppLanguage.arabic,
      strings: AppStrings(AppLanguage.arabic),
      onLanguageChanged: (_) {},
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) {
            host = context;
            return const Scaffold();
          },
        ),
      ),
    ),
  );

  Future<void> listen(
    WidgetTester tester,
    int surah,
    int ayah, {
    bool onward = false,
  }) async {
    unawaited(listenTo(host, repo.getAyah(surah, ayah)!, onward: onward));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  final dialog = find.byType(AlertDialog);

  testWidgets('streaming plays from the internet and saves nothing', (
    tester,
  ) async {
    await pump(tester);
    await listen(tester, 112, 2);
    expect(find.text('تنزيل السورة ثم استماع'), findsOneWidget);
    expect(audio.current, isNull);

    await tap(tester, 'استماع من الإنترنت');
    expect(dialog, findsNothing);
    expect(engine.loaded.single.scheme, 'https');
    expect(fetched, isEmpty);
    // Not remembered: the next one asks again.
    await listen(tester, 2, 256);
    expect(dialog, findsOneWidget);
  });

  testWidgets('downloads the whole surah and plays only the selected ayah', (
    tester,
  ) async {
    await pump(tester);
    await listen(tester, 112, 2);
    await tap(tester, 'تنزيل السورة ثم استماع');
    expect(dialog, findsNothing);
    expect(downloads.isDownloaded(audio.reciter, 112), isTrue);
    expect(engine.loaded.single.scheme, 'file');

    expect(audio.current?.ayahNumber, 2);
    // Another ayah now plays without asking.
    engine.loaded = const [];
    await listen(tester, 112, 4);
    expect(dialog, findsNothing);
    expect(engine.loaded.single.scheme, 'file');
    expect(downloads.isDownloaded(audio.reciter, 112), isTrue);
  });

  testWidgets('listening onward downloads the whole surah', (tester) async {
    await pump(tester);
    await listen(tester, 112, 2, onward: true);
    await tap(tester, 'تنزيل السورة ثم استماع');
    expect(downloads.isDownloaded(audio.reciter, 112), isTrue);
    expect(engine.loaded, hasLength(3));
    expect(engine.loaded.every((u) => u.scheme == 'file'), isTrue);
  });

  testWidgets('single playback from headphones downloads the whole surah', (
    tester,
  ) async {
    await tester.runAsync(() => audio.setContinuous(false));
    await pump(tester);
    await listen(tester, 112, 2, onward: true);
    await tap(tester, 'تنزيل السورة ثم استماع');
    expect(downloads.isDownloaded(audio.reciter, 112), isTrue);
    expect(engine.loaded, hasLength(1));
  });

  testWidgets(
    'hiding keeps progress and plays the selected ayah on completion',
    (tester) async {
      final wait = gate = Completer<void>();
      await pump(tester);
      await listen(tester, 112, 2);
      await tap(tester, 'تنزيل السورة ثم استماع');
      await tap(tester, 'إخفاء');
      expect(dialog, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(audio.current, isNull);
      wait.complete();
      await settle(tester);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('اكتمل تنزيل'), findsOneWidget);
      expect(downloads.isDownloaded(audio.reciter, 112), isTrue);
      expect(audio.current?.ayahNumber, 2);
      expect(engine.loaded.single.scheme, 'file');
    },
  );

  testWidgets('the progress circle can cancel a hidden download', (
    tester,
  ) async {
    final wait = gate = Completer<void>();
    await pump(tester);
    await listen(tester, 112, 2);
    await tap(tester, 'تنزيل السورة ثم استماع');
    await tap(tester, 'إخفاء');
    await tester.tap(find.text('0%'));
    await settle(tester);
    await tap(tester, 'إلغاء');
    wait.complete();
    await settle(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('اكتمل تنزيل'), findsNothing);
    expect(downloads.isDownloaded(audio.reciter, 112), isFalse);
    expect(audio.current, isNull);
  });

  testWidgets('cancelling stops the download and plays nothing', (
    tester,
  ) async {
    final wait = gate = Completer<void>();
    await pump(tester);
    await listen(tester, 112, 2);
    await tap(tester, 'تنزيل السورة ثم استماع');
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tap(tester, 'إلغاء');
    wait.complete();
    await settle(tester);
    expect(dialog, findsNothing);
    expect(audio.current, isNull);
    expect(downloads.has(audio.reciter, repo.getAyah(112, 2)!.id), isFalse);
  });

  testWidgets('a failed download can be tried again or streamed', (
    tester,
  ) async {
    offline = true;
    await pump(tester);
    await listen(tester, 112, 2);
    await tap(tester, 'تنزيل السورة ثم استماع');
    expect(find.text('تعذّر التنزيل، حاول مرة أخرى'), findsOneWidget);
    expect(audio.current, isNull);
    offline = false;
    await tap(tester, 'تنزيل السورة ثم استماع');
    expect(dialog, findsNothing);
    expect(engine.loaded.single.scheme, 'file');
  });

  testWidgets('a remembered choice is not asked again until changed', (
    tester,
  ) async {
    await pump(tester);
    await listen(tester, 112, 2);
    await tap(tester, 'تذكّر اختياري');
    await tap(tester, 'استماع من الإنترنت');
    expect(audio.listenMode, ListenMode.stream);
    await listen(tester, 2, 256);
    expect(dialog, findsNothing);
    expect(audio.current?.ayahNumber, 256);

    // Changed in the recitation settings: downloads without asking.
    unawaited(AudioSettingsSheet.show(host));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('تنزيل السورة ثم استماع'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, 'تنزيل السورة ثم استماع');
    expect(audio.listenMode, ListenMode.download);
    Navigator.pop(host);
    await settle(tester);
    await listen(tester, 112, 3);
    // Saving the surah is real file work: a busy machine needs longer.
    for (var i = 0; i < 50 && dialog.evaluate().isNotEmpty; i++) {
      await settle(tester);
    }
    expect(dialog, findsNothing);
    expect(downloads.isDownloaded(audio.reciter, 112), isTrue);
    expect(engine.loaded.single.scheme, 'file');
  });

  testWidgets('waits for a surah already downloading, without stopping it', (
    tester,
  ) async {
    final wait = gate = Completer<void>();
    await pump(tester);
    unawaited(downloads.downloadSurah(audio.reciter, 112));
    await settle(tester);
    await listen(tester, 112, 1, onward: true);
    await tap(tester, 'تنزيل السورة ثم استماع');
    await tap(tester, 'إلغاء');
    expect(audio.current, isNull);
    wait.complete();
    await settle(tester);
    expect(downloads.isDownloaded(audio.reciter, 112), isTrue);
  });

  testWidgets('without a player it says so instead of asking', (tester) async {
    var told = 0;
    QuranAudio.onPlayerMissing = () => told++;
    await pump(tester);
    await listen(tester, 112, 2);
    expect(dialog, findsNothing);
    expect(told, 1);
  });
}
