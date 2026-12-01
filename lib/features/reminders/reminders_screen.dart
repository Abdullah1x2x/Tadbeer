import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:uuid/uuid.dart';

import '../../app/localization.dart';
import '../../core/theme/theme.dart';
import '../../core/design_system/design_system.dart';
import '../../core/motion/app_motion.dart';
import 'local_reminder_service.dart';
import '../../data/storage/user_data_store.dart';
import '../../data/models/reminder_model.dart';
import '../../core/design_system/app_icons.dart';
import '../duas/data/adhkar_reminders.dart';
import '../duas/data/adhkar_repository.dart';
import '../journey/portion_reminder.dart';
import '../journey/streak_reminder.dart';
import '../onboarding/tour/section_guide.dart';

/// إدارة التذكيرات: إضافتها وتعديلها وتجربتها، بإشعار عادي أو منبه.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key, this.showNotifications = false});

  final bool showNotifications;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late bool _showAlarms = !widget.showNotifications;
  final _failedSchedules = <String>{};

  /// يفتح حوار إضافة تذكير أو تعديل [existing].
  Future<void> _openReminderDialog([
    ReminderItem? existing,
    String? presetId,
    String? presetTitle,
  ]) async {
    final l10n = context.l10n;
    final reminder = await showDialog<ReminderItem>(
      context: context,
      builder: (dialogCtx) => _AddOrEditReminderDialog(
        existing: existing,
        defaultTitle: presetTitle ?? l10n.defaultReminderTitle,
        presetId: presetId,
        initialAlertType: _showAlarms
            ? ReminderAlertType.alarm
            : ReminderAlertType.notification,
      ),
    );

    if (reminder != null && reminder.isEnabled && mounted) {
      final modeLabel = reminder.alertType == ReminderAlertType.alarm
          ? l10n.alarmAlert
          : l10n.notificationAlert;
      final scheduled = await LocalReminderService.instance
          .hasScheduledReminder(reminder);
      if (!mounted) return;
      _updateScheduleStatus(reminder.id, scheduled);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            scheduled
                ? l10n.reminderScheduledSuccess(modeLabel)
                : l10n.reminderScheduleFailed,
            style: TextStyle(
              fontFamily: l10n.isArabic ? 'IBMPlexSansArabic' : null,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _testCurrentSection() async {
    final l10n = context.l10n;
    final isAlarm = _showAlarms;
    final sent = await LocalReminderService.instance.showTestNotification(
      alertType: isAlarm
          ? ReminderAlertType.alarm
          : ReminderAlertType.notification,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent
              ? (isAlarm
                    ? l10n.testAlarmSentSuccess
                    : l10n.testNotificationSentSuccess)
              : l10n.testAlertPermissionError,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Directionality(
      textDirection: context.currentLanguage.direction,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Text(
            l10n.reminderCenterTitle,
            style: const TextStyle(
              fontFamily: 'IBMPlexSansArabic',
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            GuideButton(
              topic: _showAlarms ? GuideTopic.alarms : GuideTopic.reminders,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openReminderDialog(),
          backgroundColor: AppColors.olive,
          foregroundColor: Colors.white,
          icon: Icon(_showAlarms ? AppIcons.alarm : AppIcons.bell),
          label: Text(
            _showAlarms ? l10n.addReminder : l10n.addNotificationReminder,
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(l10n.reminders)),
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.notificationReminders),
                  ),
                ],
                selected: {_showAlarms},
                onSelectionChanged: (selection) {
                  setState(() => _showAlarms = selection.single);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _showAlarms
                    ? l10n.alarmPresetsDescription
                    : l10n.notificationRemindersDescription,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            TextButton.icon(
              onPressed: _testCurrentSection,
              icon: Icon(_showAlarms ? AppIcons.alarm : AppIcons.bell),
              label: Text(
                _showAlarms ? l10n.testAlarmNow : l10n.testReminderNow,
              ),
            ),
            _ReminderHealthNotice(showAlarms: _showAlarms),
            Expanded(child: _buildList(l10n)),
          ],
        ),
      ),
    );
  }

  Future<bool> _setReminderEnabled(ReminderItem reminder, bool enabled) async {
    final updated = reminder.copyWith(isEnabled: enabled);
    await UserDataStore.instance.putReminder(updated);
    final service = LocalReminderService.instance;
    await service.scheduleReminder(updated);
    final scheduled = !enabled || await service.hasScheduledReminder(updated);
    if (mounted) _updateScheduleStatus(reminder.id, scheduled);
    if (!scheduled && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.reminderScheduleFailed)),
      );
    }
    return scheduled;
  }

  void _updateScheduleStatus(String id, bool scheduled) {
    setState(() {
      if (scheduled) {
        _failedSchedules.remove(id);
      } else {
        _failedSchedules.add(id);
      }
    });
  }

  Widget _presetTile(
    String id,
    String title,
    ReminderItem? reminder, {
    required bool available,
    TimeOfDay? alarmTime,
    ReminderItem? otherReminder,
  }) {
    final l10n = context.l10n;
    final isSalawat = id == salawatReminderId;
    final enabled =
        (reminder?.isEnabled ?? false) &&
        !(reminder?.hasOnceReminderFired() ?? false);
    final time = reminder?.time ?? alarmTime;
    final preset =
        reminder ??
        (alarmTime == null
            ? null
            : ReminderItem(
                id: presetAlarmId(id),
                title: title,
                hour: alarmTime.hour,
                minute: alarmTime.minute,
                repeatMode: ReminderRepeatMode.daily,
                alertType: ReminderAlertType.alarm,
                isEnabled: false,
                createdAt: DateTime.now(),
              ));
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: Text(title),
            subtitle: reminder != null && _failedSchedules.contains(reminder.id)
                ? Text(l10n.reminderScheduleFailed)
                : !available && !enabled
                ? Text(l10n.portionReminderRequiresPlan)
                : isSalawat
                ? enabled && reminder != null
                      ? Text(_salawatSummary(context, reminder))
                      : null
                : time == null
                ? null
                : Text(formatReminderTime(context, time.hour, time.minute)),
            value: enabled,
            onChanged: available || enabled
                ? (value) async {
                    if (value && isSalawat) {
                      await _openReminderDialog(reminder, id, title);
                    } else if (!value && reminder != null) {
                      await _setReminderEnabled(reminder, false);
                    } else if (preset != null) {
                      await _enablePresetAlarm(preset, otherReminder);
                    }
                  }
                : null,
          ),
          if ((enabled && isSalawat) || (!isSalawat && preset != null))
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12, bottom: 4),
              child: TextButton(
                onPressed: isSalawat
                    ? () => _openReminderDialog(reminder, id, title)
                    : () => _editPresetTime(preset!, otherReminder),
                child: Text(
                  isSalawat
                      ? l10n.editNotificationReminder
                      : l10n.editPresetAlarmTime,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _editPresetTime(ReminderItem alarm, ReminderItem? other) async {
    final time = await showTimePicker(
      context: context,
      initialTime: alarm.time,
    );
    if (time == null || !mounted || time == alarm.time) return;
    final updated = alarm.copyWith(hour: time.hour, minute: time.minute);
    if (updated.isEnabled) {
      await _enablePresetAlarm(updated, other);
    } else {
      await _setReminderEnabled(updated, false);
    }
  }

  Future<void> _enablePresetAlarm(
    ReminderItem alarm,
    ReminderItem? other,
  ) async {
    var replaceOther = false;
    if (other != null && other.isEnabled && other.time == alarm.time) {
      final l10n = context.l10n;
      final keepBoth = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.overlappingReminderTitle),
          content: Text(l10n.overlappingReminderBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.useAlarmOnly),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.keepBothReminders),
            ),
          ],
        ),
      );
      if (keepBoth == null || !mounted) return;
      replaceOther = !keepBoth;
    }
    final scheduled = await _setReminderEnabled(alarm, true);
    if (replaceOther && other != null) {
      if (scheduled) {
        await _setReminderEnabled(other, false);
      } else {
        await _setReminderEnabled(alarm, false);
      }
    }
  }

  String _salawatSummary(BuildContext context, ReminderItem reminder) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final at = reminder.scheduledFor?.toLocal();
    final today = DateTime(
      now.year,
      now.month,
      now.day,
      reminder.hour,
      reminder.minute,
    );
    final isToday = at == null
        ? today.isAfter(now)
        : DateUtils.isSameDay(at, now);
    final day = isToday ? l10n.salawatToday : l10n.salawatTomorrow;
    final time = formatReminderTime(context, reminder.hour, reminder.minute);
    final schedule = reminder.salawatReadAloud == null
        ? time
        : reminder.repeatMode == ReminderRepeatMode.once
        ? '${l10n.repeatOnce} · $day $time'
        : _salawatIntervalLabel(l10n, reminder.intervalMinutes);
    if (reminder.salawatReadAloud == null) return schedule;
    return '$schedule · ${reminder.salawatReadAloud! ? l10n.salawatReadAloud : l10n.salawatNotificationTone}';
  }

  Widget _buildList(AppStrings l10n) {
    return ListenableBuilder(
      listenable: UserDataStore.instance,
      builder: (context, _) {
        final store = UserDataStore.instance;
        final morningId = AdhkarReminders.idFor(AdhkarCategory.morning);
        final eveningId = AdhkarReminders.idFor(AdhkarCategory.evening);
        final presets = _showAlarms
            ? {
                morningId: (
                  l10n.morningAdhkarReminder,
                  const TimeOfDay(hour: 6, minute: 0),
                ),
                eveningId: (
                  l10n.eveningAdhkarReminder,
                  const TimeOfDay(hour: 17, minute: 30),
                ),
                'quran_reading': (
                  l10n.defaultReminderTitle,
                  const TimeOfDay(hour: 20, minute: 0),
                ),
                portionReminderId: (
                  l10n.portionReminderPreset,
                  const TimeOfDay(hour: 20, minute: 0),
                ),
                streakReminderId: (
                  l10n.streakReminder,
                  const TimeOfDay(hour: streakReminderDefaultHour, minute: 0),
                ),
              }
            : {salawatReminderId: (l10n.salawatReminder, null)};
        final saved = {
          for (final reminder in store.reminders) reminder.id: reminder,
        };
        final type = _showAlarms
            ? ReminderAlertType.alarm
            : ReminderAlertType.notification;
        final custom = store.reminders.where(
          (r) =>
              !presets.containsKey(r.id) &&
              !presets.keys.any((id) => r.id == presetAlarmId(id)) &&
              r.alertType == type,
        );

        return ListView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 88),
          children: [
            if (_showAlarms)
              Text(
                l10n.readyReminders,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            for (final entry in presets.entries)
              _presetTile(
                entry.key,
                entry.value.$1,
                _showAlarms && saved[entry.key]?.alertType != type
                    ? saved[presetAlarmId(entry.key)]
                    : saved[entry.key],
                alarmTime: entry.value.$2,
                otherReminder:
                    _showAlarms &&
                        saved[entry.key]?.alertType ==
                            ReminderAlertType.notification
                    ? saved[entry.key]
                    : null,
                available:
                    entry.key != portionReminderId ||
                    (store.journey.plan?.isComplete == false),
              ),
            if (custom.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                _showAlarms ? l10n.savedAlarms : l10n.savedNotifications,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final reminder in custom)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _ReminderCard(
                    reminder: reminder,
                    onEdit: () => _openReminderDialog(reminder),
                    onToggle: (value) async {
                      await _setReminderEnabled(reminder, value);
                    },
                    onDelete: () async {
                      await LocalReminderService.instance.cancelReminder(
                        reminder,
                      );
                      await store.removeReminder(reminder.id);
                    },
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// ينبّه إن كانت التذكيرات لن تصل في وقتها، وفيه زر يصلح ذلك.
///
/// يُفحص عند الفتح وعند العودة من الإعدادات؛ ولا يُطلب إذن إلا بنقر القارئ.
class _ReminderHealthNotice extends StatefulWidget {
  const _ReminderHealthNotice({required this.showAlarms});

  final bool showAlarms;

  @override
  State<_ReminderHealthNotice> createState() => _ReminderHealthNoticeState();
}

class _ReminderHealthNoticeState extends State<_ReminderHealthNotice> {
  static const _batteryKey = 'battery_hint';

  /// صنّاع يوقفون التطبيقات في الخلفية افتراضياً.
  static const _strictMakers = {
    'xiaomi',
    'redmi',
    'poco',
    'huawei',
    'honor',
    'oppo',
    'realme',
    'oneplus',
    'vivo',
  };

  late final AppLifecycleListener _lifecycle;
  ({bool notifications, bool exactAlarms})? _status;
  bool _strictMaker = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final service = LocalReminderService.instance;
    final status = await service.permissionStatus();
    final maker = (await service.manufacturer())?.toLowerCase();
    if (!mounted) return;
    setState(() {
      _status = status;
      _strictMaker = maker != null && _strictMakers.contains(maker);
    });
  }

  Future<void> _enableNotifications() async {
    final service = LocalReminderService.instance;
    await service.requestPermissions();
    // بعد رفضين لا يعرض أندرويد الطلب، فتبقى الإعدادات.
    if ((await service.permissionStatus()).notifications == false) {
      await service.openSystemSettings(notifications: true);
    }
    await _refresh();
  }

  Future<void> _dismissBattery() async {
    await UserDataStore.instance.saveFeatureState(_batteryKey, {
      'dismissed': true,
    });
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (defaultTargetPlatform == TargetPlatform.linux) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(l10n.reminderPlatformUnavailable),
      );
    }
    final status = _status;
    if (status == null || !Platform.isAndroid) return const SizedBox.shrink();
    final service = LocalReminderService.instance;
    if (!status.notifications) {
      return _Notice(
        text: l10n.notificationsOffNotice,
        action: l10n.enablePermission,
        onAction: _enableNotifications,
      );
    }
    if (widget.showAlarms && !status.exactAlarms) {
      return _Notice(
        text: l10n.exactAlarmsOffNotice,
        action: l10n.enablePermission,
        onAction: () => service.requestExactAlarms().then((_) => _refresh()),
      );
    }
    final dismissed =
        UserDataStore.instance.featureState(_batteryKey)['dismissed'] == true;
    if (_strictMaker && !dismissed) {
      return _Notice(
        text: l10n.batteryHintNotice,
        action: l10n.openSettings,
        onAction: service.openSystemSettings,
        onClose: _dismissBattery,
      );
    }
    return const SizedBox.shrink();
  }
}

/// شريط تنبيه أعلى الشاشة بزر واحد، ويُغلق إن أعطي [onClose].
class _Notice extends StatelessWidget {
  final String text;
  final String action;
  final VoidCallback onAction;
  final VoidCallback? onClose;

  const _Notice({
    required this.text,
    required this.action,
    required this.onAction,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
          child: Row(
            children: [
              Icon(AppIcons.bellRinging, color: scheme.onErrorContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontFamily: 'IBMPlexSansArabic',
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
              TextButton(onPressed: onAction, child: Text(action)),
              if (onClose != null)
                IconButton(
                  onPressed: onClose,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close),
                  color: scheme.onErrorContainer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// حوار إضافة أو تعديل تنبيه قراءة مع إدارة دورة حياة حقول الإدخال بأمان.
class _AddOrEditReminderDialog extends StatefulWidget {
  final ReminderItem? existing;
  final String defaultTitle;
  final String? presetId;
  final ReminderAlertType initialAlertType;

  const _AddOrEditReminderDialog({
    this.existing,
    required this.defaultTitle,
    this.presetId,
    required this.initialAlertType,
  });

  @override
  State<_AddOrEditReminderDialog> createState() =>
      _AddOrEditReminderDialogState();
}

class _AddOrEditReminderDialogState extends State<_AddOrEditReminderDialog> {
  late final TextEditingController _titleController;
  late TimeOfDay _selectedTime;
  late ReminderRepeatMode _repeatMode;
  late final ReminderAlertType _alertType;
  AudioPlayer? _previewPlayer;
  bool _previewing = false;
  bool _previewBusy = false;
  int _previewRequest = 0;
  late final List<int> _selectedDays;
  late bool _readAloud;
  static const _intervalOptions = [5, 10, 15, 20, 25, 30];
  static const _customInterval = 0;
  late int _intervalChoice;
  late final TextEditingController _intervalController;

  int? get _intervalMinutes {
    if (_intervalChoice != _customInterval) return _intervalChoice;
    final digits = _intervalController.text.trim().replaceAllMapped(
      RegExp('[٠-٩۰-۹]'),
      (match) => ('٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹'.indexOf(match[0]!) % 10).toString(),
    );
    final value = int.tryParse(digits);
    return value != null && value > 0 ? value : null;
  }

  bool _saving = false;

  bool get _isSalawat => widget.presetId == salawatReminderId;
  bool get _isPreset => widget.presetId != null;

  @override
  void initState() {
    super.initState();
    _selectedTime =
        widget.existing?.time ?? const TimeOfDay(hour: 6, minute: 0);
    final existing = widget.existing;
    _repeatMode = _isSalawat
        ? (existing?.salawatReadAloud == null
              ? ReminderRepeatMode.once
              : existing!.repeatMode)
        : existing?.repeatMode ?? ReminderRepeatMode.daily;
    _readAloud = existing?.salawatReadAloud ?? false;
    final savedInterval = existing?.intervalMinutes ?? 30;
    final interval = savedInterval > 0 ? savedInterval : 30;
    _intervalController = TextEditingController(text: interval.toString());
    _intervalChoice = _intervalOptions.contains(interval)
        ? interval
        : _customInterval;
    _alertType = _isSalawat
        ? ReminderAlertType.notification
        : existing?.alertType ?? widget.initialAlertType;
    _selectedDays = List.from(
      widget.existing?.selectedDays.isNotEmpty == true
          ? widget.existing!.selectedDays
          : [1, 2, 3, 4, 5, 6, 7],
    );
    _titleController = TextEditingController(
      text: widget.existing?.title ?? widget.defaultTitle,
    );
  }

  @override
  void dispose() {
    _previewPlayer?.dispose();
    _titleController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _toggleSalawatPreview() async {
    final request = ++_previewRequest;
    final player = _previewPlayer ??= AudioPlayer();
    setState(() => _previewBusy = true);
    try {
      if (_previewing) {
        await player.stop();
        return;
      }
      await player.setUrl(
        'android.resource://org.tadbeer.quran/raw/salawat_reminder',
      );
      if (!mounted) return;
      setState(() {
        _previewing = true;
        _previewBusy = false;
      });
      await player.play();
      if (mounted && request == _previewRequest && player.playing) {
        setState(() => _previewBusy = true);
        await player.stop();
      }
    } catch (_) {
      if (mounted && request == _previewRequest) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.salawatPreviewFailed)),
        );
      }
    } finally {
      if (mounted && request == _previewRequest) {
        setState(() {
          _previewing = false;
          _previewBusy = false;
        });
      }
    }
  }

  void _toggleDay(int day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        if (_selectedDays.length > 1) _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final now = DateTime.now();
    final today = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final isToday = today.isAfter(now);

    return AlertDialog(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.comsilkLight,
      title: Text(
        _isPreset
            ? widget.defaultTitle
            : widget.existing == null
            ? (_alertType == ReminderAlertType.alarm
                  ? l10n.addReminder
                  : l10n.addNotificationReminder)
            : l10n.editReminder,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'IBMPlexSansArabic',
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_isPreset) ...[
              TextField(
                controller: _titleController,
                style: const TextStyle(fontFamily: 'IBMPlexSansArabic'),
                decoration: InputDecoration(
                  labelText: l10n.reminderTitle,
                  labelStyle: const TextStyle(fontFamily: 'IBMPlexSansArabic'),
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurface : AppColors.comsilk,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (_isSalawat)
              SegmentedButton<ReminderRepeatMode>(
                segments: [
                  ButtonSegment(
                    value: ReminderRepeatMode.once,
                    label: Text(l10n.repeatOnce),
                  ),
                  ButtonSegment(
                    value: ReminderRepeatMode.daily,
                    label: Text(l10n.intervalRepeat),
                  ),
                ],
                selected: {_repeatMode},
                onSelectionChanged: (selection) =>
                    setState(() => _repeatMode = selection.single),
              ),
            if (_isSalawat) const SizedBox(height: 12),
            if (!_isSalawat || _repeatMode == ReminderRepeatMode.once)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: AppColors.border(context)),
                ),
                tileColor: isDark ? AppColors.darkSurface : AppColors.comsilk,
                leading: Icon(AppIcons.clock, color: AppColors.olive),
                title: Text(
                  _isSalawat
                      ? (isToday ? l10n.salawatToday : l10n.salawatTomorrow)
                      : l10n.reminderTime,
                  style: const TextStyle(
                    fontFamily: 'IBMPlexSansArabic',
                    fontSize: 14,
                  ),
                ),
                trailing: Text(
                  formatReminderTime(
                    context,
                    _selectedTime.hour,
                    _selectedTime.minute,
                  ),
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.olive,
                  ),
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _selectedTime,
                    builder: (context, child) {
                      return MediaQuery(
                        data: MediaQuery.of(context)
                            .copyWith(alwaysUse24HourFormat: false),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null && mounted) {
                    setState(() => _selectedTime = picked);
                  }
                },
              ),
            const SizedBox(height: 16),

            if (!_isPreset) ...[
              Text(
                l10n.repeatMode,
                style: TextStyle(
                  fontFamily: 'IBMPlexSansArabic',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.comsilk : AppColors.oliveDark,
                ),
              ),
              RadioGroup<ReminderRepeatMode>(
                groupValue: _repeatMode,
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _repeatMode = val);
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<ReminderRepeatMode>(
                      value: ReminderRepeatMode.daily,
                      activeColor: AppColors.olive,
                      title: Text(
                        l10n.repeatDaily,
                        style: const TextStyle(fontFamily: 'IBMPlexSansArabic'),
                      ),
                    ),
                    if (!_isPreset)
                      RadioListTile<ReminderRepeatMode>(
                        value: ReminderRepeatMode.once,
                        activeColor: AppColors.olive,
                        title: Text(
                          l10n.repeatOnce,
                          style: const TextStyle(
                            fontFamily: 'IBMPlexSansArabic',
                          ),
                        ),
                      ),
                    RadioListTile<ReminderRepeatMode>(
                      value: ReminderRepeatMode.weekdays,
                      activeColor: AppColors.olive,
                      title: Text(
                        l10n.selectDays,
                        style: const TextStyle(fontFamily: 'IBMPlexSansArabic'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // اختيار الأيام، لتكرار "أيام محددة".
            if (_repeatMode == ReminderRepeatMode.weekdays) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _DayChip(
                    day: 6,
                    label: l10n.daySat,
                    selected: _selectedDays.contains(6),
                    onToggle: () => _toggleDay(6),
                  ),
                  _DayChip(
                    day: 7,
                    label: l10n.daySun,
                    selected: _selectedDays.contains(7),
                    onToggle: () => _toggleDay(7),
                  ),
                  _DayChip(
                    day: 1,
                    label: l10n.dayMon,
                    selected: _selectedDays.contains(1),
                    onToggle: () => _toggleDay(1),
                  ),
                  _DayChip(
                    day: 2,
                    label: l10n.dayTue,
                    selected: _selectedDays.contains(2),
                    onToggle: () => _toggleDay(2),
                  ),
                  _DayChip(
                    day: 3,
                    label: l10n.dayWed,
                    selected: _selectedDays.contains(3),
                    onToggle: () => _toggleDay(3),
                  ),
                  _DayChip(
                    day: 4,
                    label: l10n.dayThu,
                    selected: _selectedDays.contains(4),
                    onToggle: () => _toggleDay(4),
                  ),
                  _DayChip(
                    day: 5,
                    label: l10n.dayFri,
                    selected: _selectedDays.contains(5),
                    onToggle: () => _toggleDay(5),
                  ),
                ],
              ),
            ],
            if (_isSalawat && _repeatMode != ReminderRepeatMode.once) ...[
              DropdownButtonFormField<int>(
                initialValue: _intervalChoice,
                decoration: InputDecoration(
                  labelText: l10n.salawatIntervalLabel,
                ),
                items: [
                  for (final minutes in _intervalOptions)
                    DropdownMenuItem(
                      value: minutes,
                      child: Text(_salawatIntervalLabel(l10n, minutes)),
                    ),
                  DropdownMenuItem(
                    value: _customInterval,
                    child: Text(l10n.customReminderInterval),
                  ),
                ],
                onChanged: (value) => setState(() => _intervalChoice = value!),
              ),
              if (_intervalChoice == _customInterval) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _intervalController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.customReminderInterval,
                    errorText: _intervalMinutes == null
                        ? l10n.invalidReminderInterval
                        : null,
                  ),
                ),
              ],
            ],
            if (_isSalawat &&
                defaultTargetPlatform == TargetPlatform.android) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.salawatReadAloud),
                subtitle: _readAloud
                    ? null
                    : Text(l10n.salawatNotificationTone),
                value: _readAloud,
                onChanged: (value) => setState(() => _readAloud = value),
              ),
              TextButton.icon(
                onPressed: _previewBusy ? null : _toggleSalawatPreview,
                icon: Icon(
                  _previewing ? Icons.stop_rounded : AppIcons.headphones,
                ),
                label: Text(
                  _previewing ? l10n.salawatPreviewStop : l10n.salawatPreview,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            l10n.cancel,
            style: TextStyle(
              fontFamily: l10n.isArabic ? 'IBMPlexSansArabic' : null,
            ),
          ),
        ),
        ElevatedButton(
          onPressed:
              _saving ||
                  (_isSalawat &&
                      _repeatMode != ReminderRepeatMode.once &&
                      _intervalMinutes == null)
              ? null
              : () async {
                  setState(() => _saving = true);
                  try {
                    final reminder = ReminderItem(
                      id:
                          widget.existing?.id ??
                          widget.presetId ??
                          const Uuid().v4(),
                      title: _titleController.text.trim().isNotEmpty
                          ? _titleController.text.trim()
                          : widget.defaultTitle,
                      hour: _selectedTime.hour,
                      minute: _selectedTime.minute,
                      repeatMode: _repeatMode,
                      alertType: _alertType,
                      selectedDays: _selectedDays,
                      salawatReadAloud: _isSalawat ? _readAloud : null,
                      intervalMinutes: _intervalMinutes ?? 30,
                      isEnabled:
                          _isSalawat || (widget.existing?.isEnabled ?? true),
                      createdAt: widget.existing?.createdAt ?? DateTime.now(),
                    );

                    await UserDataStore.instance.putReminder(reminder);
                    await LocalReminderService.instance.scheduleReminder(
                      reminder,
                    );
                    if (context.mounted) Navigator.pop(context, reminder);
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.olive,
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  l10n.save,
                  style: TextStyle(
                    fontFamily: l10n.isArabic ? 'IBMPlexSansArabic' : null,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ],
    );
  }
}

String _salawatIntervalLabel(AppStrings l10n, int minutes) => switch (minutes) {
  5 || 10 => l10n.salawatShortInterval(l10n.digits(minutes)),
  60 => l10n.salawatEveryHour,
  120 => l10n.salawatEveryTwoHours,
  180 => l10n.salawatEveryThreeHours,
  240 => l10n.salawatEveryFourHours,
  _ => l10n.salawatInterval(l10n.digits(minutes)),
};

/// شريحة يوم من أيام الأسبوع.
class _DayChip extends StatelessWidget {
  final int day;
  final String label;
  final bool selected;
  final VoidCallback onToggle;

  const _DayChip({
    required this.day,
    required this.label,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: const TextStyle(fontFamily: 'IBMPlexSansArabic', fontSize: 12),
      ),
      selected: selected,
      selectedColor: AppColors.olive.withValues(alpha: 0.25),
      checkmarkColor: AppColors.oliveDark,
      onSelected: (_) => onToggle(),
    );
  }
}

/// بطاقة تذكير: الوقت، ونوع التنبيه، ومفتاح التفعيل.
class _ReminderCard extends StatelessWidget {
  final ReminderItem reminder;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String repeatSubtitle;
    switch (reminder.repeatMode) {
      case ReminderRepeatMode.daily:
        repeatSubtitle = l10n.repeatDaily;
        break;
      case ReminderRepeatMode.weekdays:
        repeatSubtitle = l10n.specificDays;
        break;
      case ReminderRepeatMode.once:
        repeatSubtitle = l10n.repeatOnce;
        break;
    }

    final isAlarm = reminder.alertType == ReminderAlertType.alarm;
    final alertTypeLabel = isAlarm ? l10n.alarmAlert : l10n.notificationAlert;
    final alertTypeIcon = isAlarm ? AppIcons.alarm : AppIcons.bell;
    final accent = reminder.isEnabled
        ? AppColors.cyberEmerald
        : AppColors.olive.withValues(alpha: 0.5);

    return FuturisticCard(
      accentColor: accent,
      showTopAccentGlow: reminder.isEnabled,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: AppMotion.normal,
                    curve: AppMotion.standard,
                    style: TextStyle(
                      fontFamily: context.l10n.isArabic ? 'Amiri' : null,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: reminder.isEnabled
                          ? (isDark ? AppColors.comsilk : AppColors.oliveDark)
                          : (isDark ? AppColors.nightSubtitle : Colors.grey),
                    ),
                    child: Text(
                      formatReminderTime(
                        context,
                        reminder.hour,
                        reminder.minute,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        alertTypeIcon,
                        size: 13,
                        color: AppColors.cyberEmerald,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '$alertTypeLabel • $repeatSubtitle',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: context.l10n.isArabic
                                ? 'IBMPlexSansArabic'
                                : null,
                            fontSize: 12,
                            color: isDark
                                ? AppColors.nightSubtitle
                                : AppColors.daySubtitle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedDefaultTextStyle(
                  duration: AppMotion.normal,
                  curve: AppMotion.standard,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: reminder.isEnabled
                        ? (isDark
                              ? AppColors.nightQuranText
                              : AppColors.dayQuranText)
                        : (isDark
                              ? AppColors.nightSubtitle
                              : AppColors.daySubtitle),
                  ),
                  child: Text(reminder.title),
                ),
              ],
            ),
          ),

          Switch(
            value: reminder.isEnabled,
            activeThumbColor: AppColors.cyberEmerald,
            activeTrackColor: AppColors.cyberEmerald.withValues(alpha: 0.4),
            onChanged: onToggle,
          ),

          PopupMenuButton<String>(
            icon: appMenuIcon,
            onSelected: (val) {
              if (val == 'edit') onEdit();
              if (val == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              appMenuItem(
                value: 'edit',
                icon: AppIcons.pencilSimple,
                label: l10n.edit,
              ),
              appMenuItem(
                value: 'delete',
                icon: AppIcons.trash,
                label: l10n.delete,
                destructive: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// وقت التذكير بلغة الواجهة: ص/م بالأرقام العربية، وإلا صيغة النظام.
String formatReminderTime(BuildContext context, int hour, int minute) =>
    context.currentLanguage == AppLanguage.arabic
    ? ReminderItem.formatTime12Hour(hour, minute)
    : MaterialLocalizations.of(context)
          .formatTimeOfDay(TimeOfDay(hour: hour, minute: minute));
