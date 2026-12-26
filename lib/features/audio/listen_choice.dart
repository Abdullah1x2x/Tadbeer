/// الاستماع من المصحف: ما ليس على الجهاز يختار القارئ تنزيله أو سماعه من
/// الإنترنت مباشرة، ويمكن أن يُحفظ اختياره.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/localization.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/theme/theme.dart';
import '../../data/quran/quran_models.dart';
import '../../data/quran/quran_repository.dart';
import 'audio_downloads.dart';
import 'quran_audio.dart';
import 'reciters.dart';

/// يستمع إلى [ayah] وحدها، أو منها فصاعداً إن كان [onward]، بعد سؤال القارئ
/// عمّا لم يُنزّل.
///
/// [context] يجب أن يبقى بعد إغلاق ما فُتح منه الاستماع.
Future<void> listenTo(
  BuildContext context,
  Ayah ayah, {
  bool onward = false,
}) async {
  final audio = QuranAudio.instance;
  final downloads = AudioDownloads.instance;
  Future<void> play() => onward ? audio.playFrom(ayah) : audio.playAyah(ayah);

  // بلا مشغّل لا فائدة من التنزيل: التشغيل نفسه يقول ما ينقص.
  if (QuranAudio.onPlayerMissing != null) return play();
  try {
    await downloads.ready();
  } on Object {
    return play();
  }
  final reciter = audio.reciter;
  final wholeSurah = onward && audio.continuousSaved;
  final needed = wholeSurah ? AudioDownloads.filesFrom(ayah) : [ayah.id];
  final mode = audio.listenMode;
  if (mode == ListenMode.stream ||
      needed.every((id) => downloads.has(reciter, id))) {
    return play();
  }
  if (!context.mounted) return;
  final go = await showDialog<bool>(
    context: context,
    builder: (_) => _ListenDialog(
      ayah: ayah,
      reciter: reciter,
      wholeSurah: wholeSurah,
      downloadNow: mode == ListenMode.download,
    ),
  );
  if (go == true) await play();
}

enum _Step { choosing, downloading, failed }

class _ListenDialog extends StatefulWidget {
  const _ListenDialog({
    required this.ayah,
    required this.reciter,
    required this.wholeSurah,
    required this.downloadNow,
  });

  final Ayah ayah;
  final Reciter reciter;
  final bool wholeSurah;

  /// اختار القارئ التنزيل من قبل وحفظ اختياره، فيبدأ دون سؤال.
  final bool downloadNow;

  @override
  State<_ListenDialog> createState() => _ListenDialogState();
}

class _ListenDialogState extends State<_ListenDialog> {
  final _downloads = AudioDownloads.instance;
  var _step = _Step.choosing;
  bool _remember = false;

  /// أُغلقت النافذة، وقد تبقى مرسومة لحظة بعدها.
  bool _closed = false;

  /// بدأ التنزيل من هنا، فإغلاق النافذة يوقفه؛ لا من شاشة التنزيلات.
  bool _mine = false;

  int get _surah => widget.ayah.surahNumber;

  @override
  void initState() {
    super.initState();
    if (widget.downloadNow) {
      _step = _Step.downloading;
      // بعد البناء: بدء التنزيل يُعلم مستمعيه فوراً.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_closed) unawaited(_download());
      });
    }
  }

  void _choose(ListenMode mode) {
    if (_remember) unawaited(QuranAudio.instance.setListenMode(mode));
    if (mode == ListenMode.stream) {
      Navigator.pop(context, true);
    } else {
      setState(() => _step = _Step.downloading);
      unawaited(_download());
    }
  }

  Future<void> _download() async {
    final reciter = widget.reciter;
    final bool done;
    if (!widget.wholeSurah) {
      _mine = true;
      done = await _downloads.downloadAyah(reciter, widget.ayah.id);
    } else if (_downloads.progressOf(reciter, _surah) != null) {
      done = await _awaitRunning();
    } else {
      _mine = true;
      done = await _downloads.downloadSurah(reciter, _surah);
    }
    _mine = false;
    if (!mounted || _closed) return;
    if (done) {
      Navigator.pop(context, true);
    } else {
      setState(() => _step = _Step.failed);
    }
  }

  /// ينتظر تنزيلاً للسورة بدأ من شاشة التنزيلات.
  Future<bool> _awaitRunning() async {
    final ended = Completer<void>();
    void check() {
      if (!ended.isCompleted &&
          _downloads.progressOf(widget.reciter, _surah) == null) {
        ended.complete();
      }
    }

    _downloads.addListener(check);
    await ended.future;
    _downloads.removeListener(check);
    return _downloads.isDownloaded(widget.reciter, _surah);
  }

  void _onPop(bool? go) {
    _closed = true;
    if (go == true || !_mine) return;
    if (widget.wholeSurah) {
      _downloads.cancel(widget.reciter, _surah);
    } else {
      _downloads.cancelAyah(widget.reciter, widget.ayah.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surah = l10n.surahTitle(
      QuranRepository.instance.getSurah(_surah).name,
    );
    return PopScope<bool>(
      onPopInvokedWithResult: (didPop, go) {
        if (didPop) _onPop(go);
      },
      child: AlertDialog(
        icon: const Icon(AppIcons.headphones, size: 32),
        title: Text(switch (_step) {
          _Step.choosing =>
            widget.wholeSurah
                ? l10n.surahNotDownloaded(surah)
                : l10n.ayahNotDownloaded,
          _Step.downloading => l10n.downloadingRecitation,
          _Step.failed => l10n.downloadFailed,
        }, textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.reciter.name,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary(context)),
              ),
              const SizedBox(height: 16),
              if (_step == _Step.downloading)
                ListenableBuilder(
                  listenable: _downloads,
                  builder: (_, _) => LinearProgressIndicator(
                    value: widget.wholeSurah
                        ? _downloads.progressOf(widget.reciter, _surah)
                        : null,
                  ),
                )
              else ...[
                FilledButton.icon(
                  onPressed: () => _choose(ListenMode.download),
                  icon: const Icon(AppIcons.downloadSimple),
                  label: Text(
                    widget.wholeSurah
                        ? l10n.downloadSurahThenListen
                        : l10n.downloadThenListen,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _choose(ListenMode.stream),
                  icon: const Icon(AppIcons.globe),
                  label: Text(l10n.listenOnline),
                ),
              ],
              if (_step == _Step.choosing) ...[
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _remember,
                  onChanged: (v) => setState(() => _remember = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.rememberMyChoice),
                  subtitle: Text(l10n.rememberMyChoiceHint),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}
