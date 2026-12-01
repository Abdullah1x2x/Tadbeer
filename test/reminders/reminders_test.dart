import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/data/models/reminder_model.dart';
import 'package:tadbeer/features/reminders/reminders_screen.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return AppLocalizationScope(
      currentLanguage: AppLanguage.arabic,
      strings: AppStrings(AppLanguage.arabic),
      onLanguageChanged: (_) {},
      child: MaterialApp(
        home: Directionality(textDirection: TextDirection.rtl, child: child),
      ),
    );
  }

  setUp(() async {
    await UserDataStore.instance.resetAllData();
  });

  group('Reminders & Notification System Tests', () {
    test('One-time reminder is detected as fired once its moment passed', () {
      final base = ReminderItem(
        id: 'once-1',
        title: 'مرة واحدة',
        hour: 6,
        minute: 0,
        repeatMode: ReminderRepeatMode.once,
        createdAt: DateTime(2026, 1, 1),
      );
      final now = DateTime(2026, 5, 10, 12);

      // Never scheduled yet -> not fired.
      expect(base.hasOnceReminderFired(now), isFalse);

      final scheduledPast = base.copyWith(
        scheduledFor: DateTime(2026, 5, 10, 6),
      );
      expect(scheduledPast.hasOnceReminderFired(now), isTrue);

      final scheduledFuture = base.copyWith(
        scheduledFor: DateTime(2026, 5, 11, 6),
      );
      expect(scheduledFuture.hasOnceReminderFired(now), isFalse);

      // scheduledFor survives JSON round-trip.
      final restored = ReminderItem.fromJson(scheduledPast.toJson());
      expect(restored.scheduledFor, DateTime(2026, 5, 10, 6));

      // Disabling keeps the target; re-enabling or editing the time clears it
      // so a fresh date gets scheduled.
      expect(scheduledPast.copyWith(isEnabled: false).scheduledFor, isNotNull);
      expect(scheduledPast.copyWith(isEnabled: true).scheduledFor, isNull);
      expect(scheduledPast.copyWith(hour: 7).scheduledFor, isNull);

      // Repeating reminders never count as "fired".
      final daily = scheduledPast.copyWith(
        repeatMode: ReminderRepeatMode.daily,
        scheduledFor: DateTime(2026, 5, 10, 6),
      );
      expect(daily.hasOnceReminderFired(now), isFalse);
    });

    test('ReminderItem serializes and deserializes all repeat modes and alert types', () {
      final item = ReminderItem(
        id: 'rem-1',
        title: 'ورد الفجر',
        hour: 5,
        minute: 30,
        repeatMode: ReminderRepeatMode.weekdays,
        alertType: ReminderAlertType.alarm,
        selectedDays: const [1, 4, 5],
        isEnabled: true,
        createdAt: DateTime(2026, 1, 1),
      );

      final json = item.toJson();
      final restored = ReminderItem.fromJson(json);

      expect(restored.id, 'rem-1');
      expect(restored.title, 'ورد الفجر');
      expect(restored.hour, 5);
      expect(restored.minute, 30);
      expect(restored.repeatMode, ReminderRepeatMode.weekdays);
      expect(restored.alertType, ReminderAlertType.alarm);
      expect(restored.selectedDays, [1, 4, 5]);
      expect(restored.isEnabled, isTrue);
      expect(restored.formattedTime, '٠٥:٣٠ ص');
      expect(ReminderItem.formatTime12Hour(0, 0), '١٢:٠٠ ص');
      expect(ReminderItem.formatTime12Hour(12, 0), '١٢:٠٠ م');
      expect(ReminderItem.formatTime12Hour(13, 5), '٠١:٠٥ م');
    });

    testWidgets('preset alarm leaves the saved notification independent', (
      tester,
    ) async {
      final existing = ReminderItem(
        id: 'adhkar_morning',
        title: 'أذكار الصباح',
        hour: 6,
        minute: 0,
        repeatMode: ReminderRepeatMode.daily,
        createdAt: DateTime(2026, 1, 1),
      );
      await UserDataStore.instance.putReminder(existing);
      await tester.pumpWidget(buildTestWidget(const RemindersScreen()));
      await tester.pumpAndSettle();

      expect(find.text('تنبيهات جاهزة'), findsOneWidget);
      expect(find.text('إضافة تنبيه'), findsOneWidget);
      expect(find.text('إضافة تذكير'), findsNothing);
      expect(find.text('جرّب المنبّه الآن'), findsOneWidget);

      final eveningAlarm = find.widgetWithText(Card, 'أذكار المساء');
      await tester.tap(
        find.descendant(of: eveningAlarm, matching: find.text('تعديل الوقت')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pop(const TimeOfDay(hour: 18, minute: 15));
      await tester.pumpAndSettle();
      final edited = UserDataStore.instance.reminders.singleWhere(
        (r) => r.id == presetAlarmId('adhkar_evening'),
      );
      expect(edited.time, const TimeOfDay(hour: 18, minute: 15));
      expect(edited.isEnabled, isFalse);

      await tester.tap(find.widgetWithText(SwitchListTile, 'أذكار الصباح'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إبقاء الاثنين'));
      await tester.pumpAndSettle();

      final saved = {for (final r in UserDataStore.instance.reminders) r.id: r};
      expect(saved[existing.id], same(existing));
      expect(
        saved[presetAlarmId(existing.id)]?.alertType,
        ReminderAlertType.alarm,
      );
      expect(saved[presetAlarmId(existing.id)]?.isEnabled, isTrue);

      await tester.tap(find.text('الإشعارات'));
      await tester.pumpAndSettle();
      expect(find.text('إضافة تذكير'), findsOneWidget);
      final count = UserDataStore.instance.reminders.length;
      await tester.tap(find.text('جرّب التذكير الآن'));
      await tester.pumpAndSettle();
      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.textContaining('تم إرسال إشعار تجريبي الآن'), findsOneWidget);
      expect(UserDataStore.instance.reminders.length, count);
      expect(find.text('المنبّهات المحفوظة'), findsNothing);
      await tester.tap(find.text('إضافة تذكير'));
      await tester.pumpAndSettle();
      expect(find.text('منبه'), findsNothing);
      await tester.enterText(find.byType(TextField), 'ورد السحر');
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
      final custom = UserDataStore.instance.reminders.singleWhere(
        (r) => r.title == 'ورد السحر',
      );
      expect(custom.alertType, ReminderAlertType.notification);
    });
  });
}
