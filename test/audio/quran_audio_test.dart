// ignore_for_file: close_sinks
import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/audio/audio_bar.dart';
import 'package:tadbeer/features/audio/audio_downloads.dart';
import 'package:tadbeer/features/audio/quran_audio.dart';
import 'package:tadbeer/features/audio/reciters.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';

/// A player that records what it is asked and plays nothing.
class _FakeEngine implements AudioEngine {
  final indexes = StreamController<int?>.broadcast(sync: true);
  final playingStates = StreamController<bool>.broadcast(sync: true);
  final loadings = StreamController<bool>.broadcast(sync: true);
  final completions = StreamController<void>.broadcast(sync: true);
  final failures = StreamController<Object>.broadcast(sync: true);

  final calls = <String>[];
  List<Uri> loaded = const [];
  List<String> titles = const [];
  bool failLoad = false;
  bool isIdle = false;

  /// Repeats the index playing before a seek lands, as the desktop player
  /// (media_kit) does with every position update.
  bool echoes = false;
  int? _last;

  @override
  bool get idle => isIdle;

  @override
  Stream<int?> get index => indexes.stream;
  @override
  Stream<bool> get playing => playingStates.stream;
  @override
  Stream<bool> get loading => loadings.stream;
  @override
  Stream<void> get completed => completions.stream;
  @override
  Stream<Object> get errors => failures.stream;

  @override
  Future<void> load(List<AudioTrack> tracks, {int start = 0}) async {
    calls.add('load');
    if (failLoad) throw Exception('offline');
    loaded = [for (final t in tracks) t.uri];
    titles = [for (final t in tracks) t.title];
    indexes.add(_last = start);
  }

  @override
  Future<void> play() async {
    calls.add('play');
    playingStates.add(true);
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    playingStates.add(false);
  }

  @override
  Future<void> seekTo(int index) async {
    calls.add('seek $index');
    if (echoes) indexes.add(_last);
    indexes.add(_last = index);
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    playingStates.add(false);
  }
}

void main() {
  late Directory tempDir;
  final repo = QuranRepository.instance;

  /// Every file asked of the internet by the downloads.
  late List<Uri> fetched;
  late bool offline;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_audio_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
    await repo.init();
    fetched = [];
    offline = false;
    AudioDownloads.instance = AudioDownloads.at(
      Directory('${tempDir.path}/recitations'),
      (url, to) async {
        if (offline) throw const SocketException('offline');
        fetched.add(url);
        await to.writeAsBytes([1, 2, 3]);
      },
    );
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  group('AudioQueue', () {
    final husary = reciterById('ar.husary');

    test('names each ayah by its number in the Mushaf', () {
      expect(
        husary.urlFor(262).toString(),
        'https://cdn.islamic.network/quran/audio/128/ar.husary/262.mp3',
      );
      expect([for (final r in reciters) r.id], [
        'ar.minshawi',
        'ar.husary',
        'ar.abdulbasitmurattal',
        'ar.parhizgar',
      ]);
      // A removed reciter who was chosen before falls back to the first.
      expect(reciterById('ar.alafasy').id, reciters.first.id);
      expect(reciterById('nobody').id, reciters.first.id);
      expect(reciterById('ar.parhizgar').lowQuality, isTrue);
      expect(reciters.where((r) => r.lowQuality), hasLength(1));
    });

    test('a surah begun from its start opens with the basmala', () {
      final baqarah = repo.getSurah(2);
      final queue = AudioQueue.from(repo.getAyah(2, 1)!, husary);
      expect(queue.urls, hasLength(baqarah.ayahCount + 1));
      expect(queue.urls.first, husary.urlFor(1));
      expect(queue.urls[1], husary.urlFor(repo.getAyah(2, 1)!.id));
      // The basmala carries the ayah it opens.
      expect(queue.ayahs.first.ayahNumber, 1);
    });

    test('al-Fatiha, at-Tawbah and a mid-surah start add no basmala', () {
      expect(AudioQueue.from(repo.getAyah(1, 1)!, husary).urls, hasLength(7));
      expect(
        AudioQueue.from(repo.getAyah(9, 1)!, husary).urls,
        hasLength(repo.getSurah(9).ayahCount),
      );
      final kursi = repo.getAyah(2, 255)!;
      final queue = AudioQueue.from(kursi, husary);
      expect(queue.urls.first, husary.urlFor(kursi.id));
      expect(queue.ayahs.last.ayahNumber, 286);
    });

    test('repeats each ayah in place', () {
      final queue = AudioQueue.from(repo.getAyah(112, 1)!, husary, repeat: 3);
      // Basmala, then each of the four ayahs three times.
      expect(queue.urls, hasLength(1 + 4 * 3));
      expect(queue.startOf(repo.getAyah(112, 2)!), 4);
    });
  });

  group('AudioDownloads', () {
    final husary = reciterById('ar.husary');

    test('downloads a surah with its basmala, file by file', () async {
      final downloads = AudioDownloads.instance;
      expect(await downloads.downloadSurah(husary, 112), isTrue);
      // The basmala and al-Ikhlas's four ayahs.
      expect(fetched, hasLength(5));
      expect(downloads.isDownloaded(husary, 112), isTrue);
      expect(downloads.isDownloaded(husary, 113), isFalse);
      final first = repo.getAyah(112, 1)!.id;
      expect(downloads.sourceFor(husary, first).scheme, 'file');
      expect(
        File.fromUri(downloads.sourceFor(husary, first)).existsSync(),
        isTrue,
      );
      expect(
        downloads.sourceFor(reciterById('ar.minshawi'), first).scheme,
        'https',
      );
      expect(await downloads.bytesOf(husary), 15);

      // Already there: nothing is fetched again.
      fetched.clear();
      await downloads.downloadSurah(husary, 112);
      expect(fetched, isEmpty);
    });

    test('finds earlier downloads on the next start', () async {
      await AudioDownloads.instance.downloadSurah(husary, 112);
      final again = AudioDownloads.at(
        Directory('${tempDir.path}/recitations'),
        (url, to) async {},
      );
      await again.ready();
      expect(again.isDownloaded(husary, 112), isTrue);
    });

    test('keeps the basmala while another surah needs it', () async {
      final downloads = AudioDownloads.instance;
      await downloads.downloadSurah(husary, 112);
      await downloads.downloadSurah(husary, 113);
      await downloads.deleteSurah(husary, 112);
      expect(downloads.isDownloaded(husary, 112), isFalse);
      expect(downloads.isDownloaded(husary, 113), isTrue);
      await downloads.deleteSurah(husary, 113);
      expect(downloads.has(husary, 1), isFalse);
      expect(await downloads.bytesOf(husary), 0);
    });

    test('a failed download says so and keeps what it got', () async {
      final downloads = AudioDownloads.instance;
      offline = true;
      expect(await downloads.downloadSurah(husary, 114), isFalse);
      expect(downloads.failed, contains(('ar.husary', 114)));
      offline = false;
      expect(await downloads.downloadSurah(husary, 114), isTrue);
      expect(downloads.failed, isEmpty);
    });

    test('plays downloaded ayahs from the device', () async {
      final defaultReciter = reciters.first;
      await AudioDownloads.instance.downloadSurah(defaultReciter, 112);
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(112, 1)!);
      expect(engine.loaded.every((u) => u.scheme == 'file'), isTrue);
      expect(engine.titles[1], 'سورة الإخلاص · الآية ١');
    });
  });

  group('QuranAudio', () {
    test('plays from an ayah and follows the queue', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(2, 255)!);
      expect(engine.calls, ['load', 'play']);
      expect(audio.current!.ayahNumber, 255);
      expect(audio.playing, isTrue);

      engine.indexes.add(1);
      expect(audio.current!.ayahNumber, 256);

      await audio.next();
      expect(audio.current!.ayahNumber, 257);
      await audio.previous();
      expect(audio.current!.ayahNumber, 256);

      await audio.toggle();
      expect(audio.playing, isFalse);
      await audio.stop();
      expect(audio.active, isFalse);
    });

    test('pauses to reflect after each ayah, then goes on', () {
      fakeAsync((async) {
        final engine = _FakeEngine();
        final audio = QuranAudio.withEngine(engine);
        audio.setPauseSeconds(5);
        async.flushMicrotasks();
        audio.playFrom(repo.getAyah(112, 2)!);
        async.flushMicrotasks();
        engine.calls.clear();

        engine.indexes.add(1);
        expect(engine.calls, ['pause']);
        expect(audio.resting, isTrue);
        async.elapse(const Duration(seconds: 4));
        expect(engine.calls, ['pause']);
        async.elapse(const Duration(seconds: 1));
        expect(engine.calls, ['pause', 'play']);
        expect(audio.resting, isFalse);
      });
    });

    test('a repeated ayah does not pause between its readings', () {
      fakeAsync((async) {
        final engine = _FakeEngine();
        final audio = QuranAudio.withEngine(engine);
        audio.setPauseSeconds(5);
        audio.setRepeat(2);
        async.flushMicrotasks();
        audio.playFrom(repo.getAyah(112, 2)!);
        async.flushMicrotasks();
        engine.calls.clear();
        engine.indexes.add(1); // The same ayah's second reading.
        expect(engine.calls, isEmpty);
        engine.indexes.add(2); // The next ayah.
        expect(engine.calls, ['pause']);
      });
    });

    test('goes on to the next surah at the end of one', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(112, 4)!);
      engine.completions.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(audio.current!.surahNumber, 113);
      // Al-Falaq opens with the basmala.
      expect(engine.loaded.first, audio.reciter.urlFor(1));
    });

    test('says so when the recitation cannot be fetched', () async {
      final engine = _FakeEngine()..failLoad = true;
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(1, 1)!);
      expect(audio.failed, isTrue);
      expect(audio.active, isFalse);
    });

    test('one ayah plays alone, stops, and keeps the bar', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playAyah(repo.getAyah(2, 1)!);
      // No basmala, and nothing after it.
      expect(engine.loaded, [audio.reciter.urlFor(repo.getAyah(2, 1)!.id)]);
      engine.completions.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(audio.finished, isTrue);
      expect(audio.active, isTrue);
      expect(audio.current!.ayahNumber, 1);

      // Play starts the same ayah again.
      engine.calls.clear();
      await audio.toggle();
      expect(engine.calls, ['load', 'play']);
      expect(audio.finished, isFalse);
    });

    test('the one-ayah choice is saved and used by playFrom', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.setContinuous(false);
      await audio.playFrom(repo.getAyah(2, 255)!);
      expect(engine.loaded, hasLength(1));
      expect(audio.continuous, isFalse);
    });

    test('choosing one ayah mid-recitation stops at the next ayah', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(2, 255)!);
      await audio.setContinuous(false);
      engine.calls.clear();
      engine.indexes.add(1); // Ayah 256 begins.
      expect(engine.calls, ['pause']);
      expect(audio.finished, isTrue);
      expect(audio.current!.ayahNumber, 255);
    });

    test('choosing to continue after a finished ayah goes on', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playAyah(repo.getAyah(2, 255)!);
      engine.completions.add(null);
      await Future<void>.delayed(Duration.zero);
      await audio.setContinuous(true);
      expect(audio.current!.ayahNumber, 256);
      expect(audio.finished, isFalse);
    });

    test('an error mid-recitation stops the player', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(1, 1)!);
      engine.calls.clear();
      engine.failures.add(Exception('dropped'));
      await Future<void>.delayed(Duration.zero);
      expect(audio.failed, isTrue);
      expect(audio.active, isFalse);
      expect(engine.calls, ['stop']);
    });

    test('a player the system stopped starts the ayah again', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(2, 255)!);
      await audio.toggle();
      engine
        ..isIdle = true
        ..calls.clear();
      await audio.toggle();
      expect(engine.calls, ['load', 'play']);
      expect(audio.current!.ayahNumber, 255);
    });

    test('next and previous skip the reflection pause', () {
      fakeAsync((async) {
        final engine = _FakeEngine();
        final audio = QuranAudio.withEngine(engine);
        audio.setPauseSeconds(5);
        async.flushMicrotasks();
        audio.playFrom(repo.getAyah(112, 1)!);
        async.flushMicrotasks();
        engine.calls.clear();
        audio.next();
        async.flushMicrotasks();
        expect(engine.calls, isNot(contains('pause')));
        expect(audio.resting, isFalse);
      });
    });

    test('a repeated index before a jump lands does not pause or stop', () {
      fakeAsync((async) {
        final engine = _FakeEngine()..echoes = true;
        final audio = QuranAudio.withEngine(engine);
        audio.setPauseSeconds(5);
        async.flushMicrotasks();
        audio.playFrom(repo.getAyah(112, 2)!);
        async.flushMicrotasks();
        engine.calls.clear();
        audio.next();
        async.flushMicrotasks();
        expect(engine.calls, isNot(contains('pause')));
        expect(audio.resting, isFalse);
        expect(audio.current!.ayahNumber, 3);
      });
    });

    test('without a player, playing says what to install instead', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      var told = 0;
      QuranAudio.onPlayerMissing = () => told++;
      addTearDown(() => QuranAudio.onPlayerMissing = null);
      await audio.playFrom(repo.getAyah(112, 1)!);
      expect(told, 1);
      expect(engine.calls, isEmpty);
      expect(audio.active, isFalse);
    });

    test('remembers the reciter and replays the ayah in their voice', () async {
      final engine = _FakeEngine();
      final audio = QuranAudio.withEngine(engine);
      await audio.playFrom(repo.getAyah(1, 2)!);
      await audio.setReciter(reciterById('ar.minshawi'));
      expect(audio.reciter.id, 'ar.minshawi');
      expect(engine.loaded.first.path, contains('ar.minshawi'));
      expect(QuranAudio.withEngine(_FakeEngine()).reciter.id, 'ar.minshawi');
    });
  });

  testWidgets('the bar names the ayah and controls the recitation', (
    tester,
  ) async {
    final engine = _FakeEngine();
    final audio = QuranAudio.withEngine(engine);
    final previous = QuranAudio.instance;
    QuranAudio.instance = audio;
    addTearDown(() => QuranAudio.instance = previous);

    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: Center(child: AudioBar())),
        ),
      ),
    );
    expect(find.byType(IconButton), findsNothing);

    await tester.runAsync(() => audio.playFrom(repo.getAyah(2, 255)!));
    await tester.pump();
    expect(find.text('سورة البقرة · الآية ٢٥٥'), findsOneWidget);
    expect(find.text('محمد صديق المنشاوي'), findsOneWidget);

    await tester.tap(find.byTooltip('الآية التالية'));
    await tester.pump();
    expect(find.text('سورة البقرة · الآية ٢٥٦'), findsOneWidget);

    await tester.tap(find.byTooltip('إيقاف التلاوة'));
    await tester.pump();
    expect(find.byType(IconButton), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
