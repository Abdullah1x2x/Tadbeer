/// تشغيل التلاوة آيةً آية: من أي آية، مع التكرار ووقفة التدبر.
///
/// يجري التشغيل على قائمة فيها ملف لكل آية، من الآية المختارة إلى آخر سورتها ثم
/// ما بعدها. يجلب المشغّل الملفات التالية مسبقاً، فتتتابع الآيات بلا فجوة إلا
/// الوقفة التي طلبها القارئ.
library;

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/storage/user_data_store.dart';
import '../../core/utils/arabic_search_normalizer.dart';
import '../../data/quran/quran_models.dart';
import '../../data/quran/quran_repository.dart';
import 'audio_downloads.dart';
import 'recitation_handler.dart';
import 'reciters.dart';

/// ما يحتاجه التشغيل من مشغّل الصوت؛ يُستبدل في الاختبارات.
abstract class AudioEngine {
  /// رقم العنصر الجاري في القائمة.
  Stream<int?> get index;
  Stream<bool> get playing;

  /// هل ينتظر المشغّل وصول الصوت.
  Stream<bool> get loading;

  /// حين تنتهي القائمة.
  Stream<void> get completed;
  Stream<Object> get errors;

  /// هل توقف المشغّل فلا شيء فيه يُستأنف (بعد خطأ أو انقطاع من النظام).
  bool get idle;

  /// يحمّل [tracks] قائمةً جاهزة للتشغيل من [start]، ويرمي خطأ إن تعذّر جلب
  /// الملف الأول.
  Future<void> load(List<AudioTrack> tracks, {int start = 0});
  Future<void> play();
  Future<void> pause();
  Future<void> seekTo(int index);
  Future<void> stop();
}

/// مشغّل الصوت في الجهاز.
class JustAudioEngine implements AudioEngine {
  JustAudioEngine() {
    RecitationHandler.instance?.attach(_player);
  }

  final _player = AudioPlayer();

  @override
  Stream<int?> get index => _player.currentIndexStream;

  @override
  Stream<bool> get playing => _player.playingStream;

  @override
  Stream<bool> get loading => _player.processingStateStream
      .map(
        (s) => s == ProcessingState.loading || s == ProcessingState.buffering,
      )
      .distinct();

  @override
  Stream<void> get completed => _player.processingStateStream.where(
    (s) => s == ProcessingState.completed,
  );

  @override
  Stream<Object> get errors => _player.errorStream;

  @override
  bool get idle => _player.processingState == ProcessingState.idle;

  @override
  Future<void> load(List<AudioTrack> tracks, {int start = 0}) {
    // ما يعرضه الإشعار وشاشة القفل.
    RecitationHandler.instance?.setItems([
      for (final (i, t) in tracks.indexed)
        MediaItem(
          id: '$i:${t.uri}',
          title: t.title,
          artist: t.artist,
          album: 'تَدبِير',
        ),
    ]);
    return _player.setAudioSources([
      for (final t in tracks) AudioSource.uri(t.uri),
    ], initialIndex: start);
  }

  @override
  Future<void> play() async {
    // يبدأ التشغيل دون انتظار نهايته، كما تفعل play() عادة.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seekTo(int index) => _player.seek(Duration.zero, index: index);

  @override
  Future<void> stop() => _player.stop();

  Future<void> dispose() async {
    RecitationHandler.instance?.detach();
    await _player.dispose();
  }
}

/// ملف في قائمة التشغيل، وما يُعرض عنه في الإشعار.
class AudioTrack {
  final Uri uri;
  final String title;
  final String artist;

  const AudioTrack(this.uri, {required this.title, required this.artist});
}

/// قائمة التشغيل: ملف لكل عنصر، والآية التي يقرؤها.
class AudioQueue {
  final List<AudioTrack> tracks;

  /// الآية التي يقرؤها كل عنصر؛ والبسملة تحمل الآية التي تفتتحها.
  final List<Ayah> ayahs;

  const AudioQueue._(this.tracks, this.ayahs);

  /// مصدر كل عنصر.
  List<Uri> get urls => [for (final t in tracks) t.uri];

  /// من [from] إلى آخر سورتها، أو [from] وحدها إن كان [single]، كل آية
  /// [repeat] مرة، بصوت [reciter].
  ///
  /// السورة التي تبدأ من أولها تُفتتح بالبسملة، إلا الفاتحة (فهي أولها)
  /// والتوبة. ومصدر كل ملف [source]: التنزيل، أو الإنترنت افتراضياً.
  factory AudioQueue.from(
    Ayah from,
    Reciter reciter, {
    int repeat = 1,
    bool single = false,
    Uri Function(int ayahId)? source,
  }) {
    final repo = QuranRepository.instance;
    final surah = repo.getSurah(from.surahNumber);
    final uriFor = source ?? reciter.urlFor;
    final tracks = <AudioTrack>[];
    final ayahs = <Ayah>[];
    void add(int fileId, Ayah ayah) {
      tracks.add(
        AudioTrack(
          uriFor(fileId),
          title:
              'سورة ${surah.name} · الآية '
              '${ArabicSearchNormalizer.toArabicDigits(ayah.ayahNumber)}',
          artist: reciter.name,
        ),
      );
      ayahs.add(ayah);
    }

    final last = single ? from.ayahNumber : surah.ayahCount;
    for (var n = from.ayahNumber; n <= last; n++) {
      final ayah = repo.getAyah(surah.number, n);
      if (ayah == null) continue;
      if (!single && n == 1 && surah.number != 1 && surah.number != 9) {
        add(1, ayah);
      }
      for (var i = 0; i < repeat; i++) {
        add(ayah.id, ayah);
      }
    }
    return AudioQueue._(tracks, ayahs);
  }

  /// أول عنصر للآية [ayah]، أو null إن لم تكن في القائمة.
  int? startOf(Ayah ayah) {
    final i = ayahs.indexWhere((a) => a.id == ayah.id);
    return i < 0 ? null : i;
  }
}

/// ما يُفعل عند الاستماع إلى ما ليس على الجهاز.
enum ListenMode { ask, download, stream }

/// متحكم التلاوة المسموعة.
class QuranAudio extends ChangeNotifier {
  QuranAudio._(this._makeEngine);

  static QuranAudio _instance = QuranAudio._(JustAudioEngine.new);

  /// مشغّل التطبيق الوحيد.
  static QuranAudio get instance => _instance;

  /// يُضبط حين لا يوجد مشغّل صوت على الجهاز (لينكس بلا libmpv)؛ عندها يُستدعى
  /// بدل التلاوة ليقول للقارئ ما يثبّته.
  static VoidCallback? onPlayerMissing;

  /// للاختبارات: يضع مكانه مشغّلاً فوق محرك بديل.
  @visibleForTesting
  static set instance(QuranAudio audio) => _instance = audio;

  /// للاختبارات: مشغّل فوق [engine].
  @visibleForTesting
  factory QuranAudio.withEngine(AudioEngine engine) =>
      QuranAudio._(() => engine);

  final AudioEngine Function() _makeEngine;
  AudioEngine? _engine;
  final _subscriptions = <StreamSubscription<Object?>>[];

  /// المحرك، يُنشأ عند أول استخدام فلا تحتاج إليه الشاشات التي لا تشغّل شيئاً.
  AudioEngine get _player {
    final existing = _engine;
    if (existing != null) return existing;
    final engine = _engine = _makeEngine();
    final handler = RecitationHandler.instance;
    if (handler != null) {
      handler
        ..onStop = stop
        ..onPlay = () async {
          if (!playing) await toggle();
        }
        ..onPause = () async {
          if (playing || resting) await toggle();
        }
        ..onSkipToNext = next
        ..onSkipToPrevious = previous;
    }
    _subscriptions.addAll([
      engine.index.listen(_onIndex),
      engine.playing.listen((p) {
        playing = p;
        notifyListeners();
      }),
      engine.loading.listen((l) {
        loading = l;
        notifyListeners();
      }),
      engine.completed.listen((_) => _onCompleted()),
      engine.errors.listen((_) => _fail()),
    ]);
    return engine;
  }

  static const _key = 'quran_audio';

  AudioQueue? _queue;
  Timer? _pauseTimer;

  /// رقم آخر طلب تشغيل؛ يُبطل ما قبله.
  int _request = 0;
  int get request => _request;

  /// تُتلى آية واحدة ثم يتوقف التشغيل.
  bool _single = false;

  /// انتهت الآية الواحدة: يبقى الشريط ظاهراً، والتشغيل يعيدها.
  bool finished = false;

  /// القفز بالتالي والسابق لا ينتظر وقفة التدبر.
  bool _jumping = false;

  /// أقصى انتظار لجلب أول ملف قبل اعتبار التشغيل متعذراً.
  static const loadTimeout = Duration(seconds: 20);

  /// الآية الجارية، أو null حين لا شيء يُتلى.
  Ayah? current;
  bool playing = false;
  bool loading = false;

  /// يُرفع حين تعذّر جلب التلاوة، ويُمسح عند التشغيل التالي؛ تعرضه الشاشات مرة.
  bool failed = false;

  /// هل التلاوة جارية، تعمل أو موقوفة مؤقتاً.
  bool get active => current != null;

  /// هل التشغيل موقوف لوقفة ما بعد الآية.
  bool get resting => _pauseTimer?.isActive ?? false;

  Map<String, dynamic> get _saved => UserDataStore.instance.featureState(_key);

  Reciter get reciter => reciterById(_saved['reciter'] as String?);

  /// كم مرة تُقرأ كل آية.
  int get repeat => (_saved['repeat'] as int? ?? 1).clamp(1, 10);

  /// هل تتابع التلاوة بعد الآية، أم تقف عند آية واحدة؛ يختاره القارئ من
  /// الشريط ويُحفظ.
  bool get continuous => !_single;

  /// اختيار [continuous] المحفوظ، وعليه يسير [playFrom].
  bool get continuousSaved => _saved['continuous'] as bool? ?? true;

  /// ثواني الوقفة بعد كل آية للتدبر.
  int get pauseSeconds => (_saved['pause'] as int? ?? 0).clamp(0, 30);

  /// تنزيل ما ليس على الجهاز أو سماعه من الإنترنت، أو سؤال القارئ كل مرة.
  ListenMode get listenMode =>
      ListenMode.values.asNameMap()[_saved['listenMode']] ?? ListenMode.ask;

  Future<void> setListenMode(ListenMode mode) => _save('listenMode', mode.name);

  Future<void> _save(String key, Object value) async {
    await UserDataStore.instance.saveFeatureState(_key, {
      ..._saved,
      key: value,
    });
    notifyListeners();
  }

  /// يختار القارئ، ويعيد تجهيز الآية الحالية بصوته دون فرض التشغيل إذا كانت متوقفة.
  Future<void> setReciter(Reciter r) async {
    await _save('reciter', r.id);
    final now = current;
    if (now != null) {
      await _start(now, single: _single, autoPlay: playing || resting);
    }
  }

  /// تكرار كل آية، من الآية الحالية فصاعداً.
  Future<void> setRepeat(int times) async {
    await _save('repeat', times);
    final now = current;
    if (now != null) {
      await _start(now, single: _single, autoPlay: playing || resting);
    }
  }

  /// يتابع التلاوة أو يقف عند آية واحدة، من الآية الجارية فصاعداً.
  Future<void> setContinuous(bool value) async {
    _single = !value;
    await _save('continuous', value);
    // الآية الواحدة المنتهية تُكمل الآن من التي بعدها.
    final now = current;
    if (value && finished && now != null) {
      final following = _neighbour(now, 1);
      if (following != null) await _start(following, single: false);
    }
  }

  /// الوقفة بعد كل آية؛ تسري من الآية التالية.
  Future<void> setPauseSeconds(int seconds) => _save('pause', seconds);

  /// يبدأ التلاوة من [ayah]: حتى آخر السورة وما بعدها، أو [ayah] وحدها إن
  /// اختار القارئ آية واحدة.
  Future<void> playFrom(Ayah ayah) => _start(ayah, single: !continuousSaved);

  /// يتلو [ayah] وحدها ثم يتوقف.
  Future<void> playAyah(Ayah ayah) => _start(ayah, single: true);

  Future<void> _start(
    Ayah ayah, {
    required bool single,
    bool autoPlay = true,
  }) async {
    final missing = onPlayerMissing;
    if (missing != null) {
      missing();
      return;
    }
    // كل طلب يأخذ رقماً، فالطلب الأحدث وحده يكمل بعد أي انتظار.
    final request = ++_request;
    _pauseTimer?.cancel();
    failed = false;
    finished = false;
    _single = single;
    _queue = null;
    current = ayah;
    loading = true;
    notifyListeners();
    try {
      // الآيات المنزّلة تُشغّل من الجهاز، والباقي من الإنترنت.
      final downloads = AudioDownloads.instance;
      await downloads.ready();
      if (request != _request) return;
      final reciter = this.reciter;
      final queue = _queue = AudioQueue.from(
        ayah,
        reciter,
        repeat: repeat,
        single: single,
        source: (id) => downloads.sourceFor(reciter, id),
      );
      await _player.load(queue.tracks).timeout(loadTimeout);
      if (request != _request) return;
      if (autoPlay) {
        await _player.play();
      } else {
        loading = false;
        notifyListeners();
      }
    } on Object {
      if (request == _request) _fail();
    }
  }

  /// يوقف مؤقتاً أو يستأنف.
  Future<void> toggle() async {
    if (resting) {
      // النقر أثناء الوقفة بعد الآية يكمل فوراً.
      _pauseTimer?.cancel();
      await _player.play();
      notifyListeners();
    } else if (playing) {
      await _player.pause();
    } else if (active) {
      // الآية المنتهية والمشغّل الذي أوقفه النظام يبدآن الآية من جديد.
      final now = current!;
      if (finished || _player.idle) {
        await _start(now, single: _single);
      } else {
        await _player.play();
      }
    }
  }

  Future<void> next() async {
    final now = current;
    if (now == null) return;
    final following = _neighbour(now, 1);
    if (following == null) return;
    final index = _queue?.startOf(following);
    if (index != null) {
      _pauseTimer?.cancel();
      _jumping = true;
      finished = false;
      await _player.seekTo(index);
      await _player.play();
    } else {
      await _start(following, single: _single);
    }
  }

  Future<void> previous() async {
    final now = current;
    if (now == null) return;
    final before = _neighbour(now, -1);
    if (before == null) return;
    final index = _queue?.startOf(before);
    if (index != null) {
      _pauseTimer?.cancel();
      _jumping = true;
      finished = false;
      await _player.seekTo(index);
      await _player.play();
    } else {
      await _start(before, single: _single);
    }
  }

  /// يوقف التلاوة ويغلق المشغّل.
  Future<void> stop() async {
    _request++;
    _pauseTimer?.cancel();
    _queue = null;
    current = null;
    playing = false;
    loading = false;
    finished = false;
    notifyListeners();
    await _engine?.stop();
  }

  /// الآية على بعد [step] من [ayah] في المصحف، أو null عند طرفيه.
  static Ayah? _neighbour(Ayah ayah, int step) {
    final all = QuranRepository.instance.allAyahs;
    final i = ayah.id - 1 + step;
    return i < 0 || i >= all.length ? null : all[i];
  }

  void _onIndex(int? index) {
    final queue = _queue;
    if (index == null || queue == null || index >= queue.ayahs.length) return;
    final ayah = queue.ayahs[index];
    final previous = current;
    // مشغّل سطح المكتب يكرر الرقم نفسه مع كل تقدّم، فلا يُستهلك به أثر القفز.
    if (previous != null && previous.id == ayah.id) return;
    final jumped = _jumping;
    _jumping = false;
    // اختار القارئ آية واحدة أثناء التلاوة: تقف عند نهاية الجارية.
    if (!jumped && _single && previous != null && previous.id != ayah.id) {
      _finish();
      return;
    }
    current = ayah;
    // تبدأ آية جديدة: الوقفة أولاً إن طلبها القارئ.
    if (!jumped &&
        previous != null &&
        previous.id != ayah.id &&
        pauseSeconds > 0) {
      _player.pause();
      _pauseTimer?.cancel();
      _pauseTimer = Timer(Duration(seconds: pauseSeconds), () {
        if (identical(queue, _queue)) _player.play();
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void _onCompleted() {
    final ayahs = _queue?.ayahs;
    if (ayahs == null || ayahs.isEmpty) return;
    if (_single) {
      _finish();
      return;
    }
    final following = _neighbour(ayahs.last, 1);
    if (following == null) {
      stop();
      return;
    }
    // إلى السورة التالية، بعد نفس الوقفة التي بين الآيات.
    if (pauseSeconds > 0) {
      _pauseTimer?.cancel();
      _pauseTimer = Timer(
        Duration(seconds: pauseSeconds),
        () => playFrom(following),
      );
      notifyListeners();
    } else {
      playFrom(following);
    }
  }

  /// تقف التلاوة عند نهاية الآية، ويبقى الشريط عليها.
  void _finish() {
    _pauseTimer?.cancel();
    finished = true;
    playing = false;
    loading = false;
    unawaited(_engine?.pause().catchError((Object _) {}));
    notifyListeners();
  }

  /// يوقف كل شيء عند خطأ، فلا يبقى مشغّل عالق ينتظر صوتاً لن يأتي.
  void _fail() {
    _request++;
    _pauseTimer?.cancel();
    _queue = null;
    current = null;
    playing = false;
    loading = false;
    failed = true;
    notifyListeners();
    unawaited(_engine?.stop().catchError((Object _) {}));
  }

  @override
  void dispose() {
    _pauseTimer?.cancel();
    for (final s in _subscriptions) {
      s.cancel();
    }
    _subscriptions.clear();
    final handler = RecitationHandler.instance;
    if (handler != null && handler.onStop == stop) {
      handler
        ..onStop = null
        ..onPlay = null
        ..onPause = null
        ..onSkipToNext = null
        ..onSkipToPrevious = null;
    }
    final engine = _engine;
    _engine = null;
    if (engine is JustAudioEngine) {
      unawaited(engine.dispose());
    }
    super.dispose();
  }
}
