/// الاستماع من المصحف: ما ليس على الجهاز يختار القارئ تنزيله أو سماعه من
/// الإنترنت مباشرة، ويمكن أن يُحفظ اختياره.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/localization.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/theme/theme.dart';
import '../../data/quran/quran_models.dart';
import '../../data/quran/quran_repository.dart';
import '../reminders/local_reminder_service.dart';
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
  final continuous = onward && audio.continuousSaved;
  final needed = continuous ? AudioDownloads.filesFrom(ayah) : [ayah.id];
  final mode = audio.listenMode;
  if (mode == ListenMode.stream ||
      needed.every((id) => downloads.has(reciter, id))) {
    return play();
  }
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final overlay = Navigator.of(context, rootNavigator: true).overlay!;
  final l10n = context.l10n;
  final title = l10n.surahTitle(
    QuranRepository.instance.getSurah(ayah.surahNumber).name,
  );
  final complete = l10n.surahDownloadComplete(title);
  final request = audio.request;
  final job = _DownloadJob(reciter, ayah.surahNumber, title);
  final go = await showDialog<bool>(
    context: context,
    builder: (_) => _ListenDialog(
      job: job,
      reciter: reciter,
      downloadNow: mode == ListenMode.download,
    ),
  );
  if (go == true && !job.started) return play();
  if (!job.started || (go != true && !job.hidden)) return;
  if (job.hidden) {
    _ProgressBubble.show(overlay, job);
  }
  final success = await job.finished.future;
  if (job.hidden) _ProgressBubble.remove(job);
  try {
    if (!success && !downloads.failed.contains((reciter.id, job.surah))) return;
    final message = success ? complete : l10n.downloadFailed;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!job.visible ||
        lifecycle != null &&
            lifecycle != AppLifecycleState.resumed &&
            lifecycle != AppLifecycleState.inactive) {
      if (!Platform.isAndroid) {
        await LocalReminderService.instance.showImmediateNotification(
          id: 720000 + job.surah,
          title: message,
          body: reciter.name,
        );
      }
      return;
    }
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
    if (success &&
        context.mounted &&
        audio.request == request &&
        audio.reciter.id == reciter.id) {
      await play();
    }
  } finally {
    await job.window('end');
  }
}

class _DownloadJob {
  _DownloadJob(this.reciter, this.surah, this.title);
  final Reciter reciter;
  final int surah;
  final String title;
  final finished = Completer<bool>();
  bool started = false;
  bool hidden = false;
  bool mine = false;
  bool visible = true;

  // يظل المحرّك على سطح المكتب حياً عند إغلاق النافذة حتى إرسال الإشعار.
  Future<void> window(String action) async {
    if (!Platform.isLinux && !Platform.isWindows) return;
    try {
      visible =
          await const MethodChannel('tadbeer/download-window')
              .invokeMethod<bool>(action) ??
          true;
    } on MissingPluginException {
      // لا نافذة نظام في اختبارات الواجهة.
    }
  }
}

enum _Step { choosing, downloading, failed }

class _ListenDialog extends StatefulWidget {
  const _ListenDialog({
    required this.job,
    required this.reciter,
    required this.downloadNow,
  });

  final _DownloadJob job;
  final Reciter reciter;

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
  _DownloadJob get _job => widget.job;

  int get _surah => _job.surah;

  @override
  void initState() {
    super.initState();
    if (widget.downloadNow) {
      _job.started = true;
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
    final job = _job;
    final surah = _surah;
    final strings = context.l10n;
    final labels = {
      'title': '${job.title} · ${reciter.name}',
      'complete': strings.surahDownloadComplete(job.title),
      'failed': strings.downloadFailed,
      'channel': strings.recitationDownloads,
    };
    job.started = true;
    if (Platform.isAndroid && _downloads.progressOf(reciter, surah) == null) {
      await LocalReminderService.instance.requestPermissions();
      if (_closed && !job.hidden) return;
    }
    await job.window('begin');
    if (_closed && !job.hidden) {
      await job.window('end');
      return;
    }
    final bool done;
    if (_downloads.progressOf(reciter, surah) != null) {
      done = await _awaitRunning(reciter, surah);
    } else {
      job.mine = true;
      done = await _downloads.downloadSurah(
        reciter,
        surah,
        backgroundLabels: labels,
      );
    }
    job.mine = false;
    await job.window('visible');
    if (job.hidden || (done && !_closed && mounted)) {
      job.finished.complete(done);
    } else {
      await job.window('end');
    }
    if (!mounted || _closed) return;
    if (done) {
      Navigator.pop(context, true);
    } else {
      job.started = false;
      setState(() => _step = _Step.failed);
    }
  }

  /// ينتظر تنزيلاً للسورة بدأ من شاشة التنزيلات.
  Future<bool> _awaitRunning(Reciter reciter, int surah) async {
    final ended = Completer<void>();
    void check() {
      if (!ended.isCompleted && _downloads.progressOf(reciter, surah) == null) {
        ended.complete();
      }
    }

    _downloads.addListener(check);
    await ended.future;
    _downloads.removeListener(check);
    return _downloads.isDownloaded(reciter, surah);
  }

  void _onPop(bool? go) {
    _closed = true;
    if (go == true || _job.hidden || !_job.mine) return;
    _downloads.cancel(widget.reciter, _surah);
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
          _Step.choosing => l10n.surahNotDownloaded(surah),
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
                    value: _downloads.progressOf(widget.reciter, _surah),
                  ),
                )
              else ...[
                FilledButton.icon(
                  onPressed: () => _choose(ListenMode.download),
                  icon: const Icon(AppIcons.downloadSimple),
                  label: Text(l10n.downloadSurahThenListen),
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
          if (_step == _Step.downloading)
            TextButton(
              onPressed: () {
                _job.hidden = true;
                Navigator.pop(context, false);
              },
              child: Text(l10n.hideDownload),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}

/// تبقى الدائرة فوق الصفحات أثناء التنقل، وتعرض اسم السورة والإلغاء باللمس.
class _ProgressBubble extends StatefulWidget {
  const _ProgressBubble();
  static final _jobs = <_DownloadJob>[];
  static OverlayEntry? _entry;

  static void show(OverlayState overlay, _DownloadJob job) {
    if (!overlay.mounted) return;
    _jobs.add(job);
    if (_entry == null) {
      overlay.insert(
        _entry = OverlayEntry(builder: (_) => const _ProgressBubble()),
      );
    } else {
      _entry!.markNeedsBuild();
    }
  }

  static void remove(_DownloadJob job) {
    _jobs.remove(job);
    if (_jobs.isEmpty) {
      _entry?.remove();
      _entry?.dispose();
      _entry = null;
    } else {
      _entry?.markNeedsBuild();
    }
  }

  @override
  State<_ProgressBubble> createState() => _ProgressBubbleState();
}

class _ProgressBubbleState extends State<_ProgressBubble> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final downloads = AudioDownloads.instance;
    return PositionedDirectional(
      end: 14,
      top: MediaQuery.paddingOf(context).top + 76,
      child: ListenableBuilder(
        listenable: downloads,
        builder: (context, _) {
          final jobs = _ProgressBubble._jobs;
          if (jobs.isEmpty) return const SizedBox.shrink();
          final job = jobs.first;
          final progress = downloads.progressOf(job.reciter, job.surah) ?? 0;
          return Material(
            color: Theme.of(context).colorScheme.surface,
            elevation: 5,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => setState(() => expanded = !expanded),
                  child: SizedBox.square(
                    dimension: 56,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.square(
                          dimension: 44,
                          child: CircularProgressIndicator(
                            value: progress,
                            semanticsLabel: job.title,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                          ),
                        ),
                        Text(
                          '${(progress * 100).floor()}%',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                if (expanded)
                  SizedBox(
                    width:
                        MediaQuery.sizeOf(context).width
                            .clamp(0, 320)
                            .toDouble() -
                        32,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * .4,
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final item in jobs)
                              ListTile(
                                title: Text(item.title),
                                subtitle: Text(item.reciter.name),
                                trailing: item.mine
                                    ? TextButton(
                                        onPressed: () => downloads.cancel(
                                          item.reciter,
                                          item.surah,
                                        ),
                                        child: Text(context.l10n.cancel),
                                      )
                                    : null,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
