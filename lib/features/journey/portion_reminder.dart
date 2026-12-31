/// تذكير ورد الختمة اليومي بعدد الصفحات المتبقية.
///
/// نص الإشعار يثبت عند جدولته، فبدل إشعار واحد متكرر يُجدول إشعار لكل يوم من
/// الأيام القادمة يذكر صفحات يومه المتبقية، وتُعاد الجدولة كلما تغيّرت قراءة
/// اليوم أو الخطة.
library;

import 'dart:async';

import 'package:timezone/timezone.dart' as tz;

import '../prayer/prayer_schedule.dart';

import 'dart:math' as math;

import '../../data/models/reminder_model.dart';

import '../reminders/local_reminder_service.dart';
import '../../data/storage/user_data_store.dart';
import '../../data/models/reading_journey.dart';

/// معرّف ثابت، فتُحدّث الختمة الجديدة نفس التذكير بدل إضافة آخر.
const portionReminderId = 'khatma_daily_portion';

/// كم يوماً من إشعارات الورد يُجدول مسبقاً؛ ولا تذكير بعدها حتى يُفتح التطبيق.
///
/// لا تذكير يومي عام بعدها: أندرويد يبدأ التكرار اليومي من أقرب موعد قادم لا
/// من تاريخه، فيصل مع إشعار اليوم مكرراً.
const portionReminderDays = 30;

/// إشعار ورد يوم واحد.
class PortionNotice {
  final DateTime at;
  final int pages;

  const PortionNotice(this.at, this.pages);

  @override
  bool operator ==(Object other) =>
      other is PortionNotice && other.at == at && other.pages == pages;

  @override
  int get hashCode => Object.hash(at, pages);

  @override
  String toString() => 'PortionNotice($at, $pages)';
}

/// إشعارات الورد من [now] فصاعداً، في [hour]:[minute] كل يوم.
///
/// إشعار اليوم يذكر ما بقي من ورده، ويُسقط إن قُرئ الورد أو فات وقته. والأيام
/// التالية تتوقع ورداً كاملاً حتى تنفد صفحات الختمة.
List<PortionNotice> portionNotices(
  ReadingJourney journey,
  DateTime now, {
  required int hour,
  required int minute,
  int days = portionReminderDays,
}) {
  final plan = journey.plan;
  if (plan == null || plan.isComplete) return const [];
  var remaining = plan.totalPages - plan.advanced;
  final notices = <PortionNotice>[];
  for (var d = 0; d < days && remaining > 0; d++) {
    final at = DateTime(now.year, now.month, now.day + d, hour, minute);
    if (!at.isAfter(now)) continue;
    final target = d == 0
        ? math.max(0, plan.target(now) - journey.portionPagesOn(now))
        : plan.target(now);
    final pages = math.min(target, remaining);
    if (pages <= 0) continue;
    remaining -= pages;
    notices.add(PortionNotice(at, pages));
  }
  return notices;
}

List<(PrayerSlot, tz.TZDateTime, int)> prayerPortions(
  ReadingJourney journey,
  PrayerPreferences? settings,
  DateTime now, {
  required int days,
}) {
  final plan = journey.plan;
  if (settings == null || plan == null || !plan.prayerAlerts) return [];
  final result = <(PrayerSlot, tz.TZDateTime, int)>[];
  final delay = const Duration(minutes: 10);
  final times = PrayerSchedule.upcomingNotifications(
    settings.copyWith(notificationsEnabled: true),
    now.subtract(delay),
    days: days,
  );
  final slots = PrayerSlot.prayers.toList();
  var remaining = plan.totalPages - plan.advanced;
  for (final (slot, time) in times) {
    final at = time.add(delay);
    final local = at.toLocal();
    final parts = plan.portions(local);
    if (parts.isEmpty || remaining <= 0) break;
    final i = slots.indexOf(slot);
    final prior = parts.take(i).fold<int>(0, (a, b) => a + b);
    final pages = math.min(
      remaining,
      parts[i] - (plan.advancedOn(local) - prior).clamp(0, parts[i]),
    );
    if (pages > 0) {
      result.add((slot, at, pages));
      remaining -= pages;
    }
  }
  return result;
}

/// يُبقي إشعارات الورد متوافقة مع رحلة القراءة.
class PortionReminderSync {
  PortionReminderSync._();

  static String? _prayerKey;
  static String? _lastKey;
  static Future<void>? _syncing;
  static bool _resyncNeeded = false;

  /// يبدأ الاستماع للمخزن؛ يُستدعى مرة بعد جاهزيته.
  static void attach() {
    UserDataStore.instance.addListener(_onChange);
    _onChange();
  }

  static void _onChange() {
    final store = UserDataStore.instance;
    final plan = store.journey.plan;
    final keyPrayer = plan != null && plan.prayerAlerts
        ? '${plan.toJson()} ${dayKey(DateTime.now())}'
        : null;
    if (_prayerKey != keyPrayer) {
      _prayerKey = keyPrayer;
      unawaited(LocalReminderService.instance.syncPrayerNotifications());
    }
    final reminders = store.reminders
        .where(
          (r) =>
              r.isEnabled &&
              (r.id == portionReminderId ||
                  r.id == presetAlarmId(portionReminderId)),
        )
        .toList();
    if (reminders.isEmpty) {
      _lastKey = null;
      return;
    }
    final now = DateTime.now();
    final journey = store.journey;
    // تعديل التذكير يعيد جدولته بنفسه؛ هذا لتقدّم القراءة وبداية يوم جديد.
    final key = [
      for (final r in reminders) (r.id, r.hour, r.minute, r.alertType),
      dayKey(now),
      journey.portionPagesOn(now),
      journey.plan?.toJson().toString(),
    ].join('|');
    if (key == _lastKey) return;
    _lastKey = key;
    _resyncNeeded = true;
    _syncing ??= _drain();
  }

  static Future<void> _drain() async {
    try {
      while (_resyncNeeded) {
        _resyncNeeded = false;
        for (final reminder
            in UserDataStore.instance.reminders
                .where(
                  (r) =>
                      r.isEnabled &&
                      (r.id == portionReminderId ||
                          r.id == presetAlarmId(portionReminderId)),
                )
                .toList()) {
          await LocalReminderService.instance.scheduleReminder(
            reminder,
            requestPermissionIfNeeded: false,
          );
        }
      }
    } finally {
      _syncing = null;
    }
  }
}
