import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/data/models/reminder_model.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/reminders/reminders_screen.dart';
import 'package:tadbeer/features/reminders/local_reminder_service.dart';

void main() {
  test(
    'daily alert times survive storage and stay within the selected day',
    () {
      final reminder = ReminderItem(
        id: 'salawat',
        title: 'Salawat',
        hour: 9,
        minute: 0,
        repeatMode: ReminderRepeatMode.weekdays,
        selectedDays: const [DateTime.friday],
        createdAt: DateTime(2026, 1, 1),
        alertsPerDay: 3,
        intervalMinutes: 120,
      );
      final restored = ReminderItem.fromJson(reminder.toJson());
      expect(restored.selectedDays, [DateTime.friday]);
      expect(restored.dailyAlertTimes, const [
        TimeOfDay(hour: 9, minute: 0),
        TimeOfDay(hour: 11, minute: 0),
        TimeOfDay(hour: 13, minute: 0),
      ]);
      expect(restored.copyWith(hour: 22).dailyAlertTimes, const [
        TimeOfDay(hour: 22, minute: 0),
      ]);
      final legacy = reminder.toJson()
        ..remove('alertsPerDay')
        ..remove('intervalMinutes');
      expect(ReminderItem.fromJson(legacy).dailyAlertTimes, [reminder.time]);
    },
  );
  testWidgets('Salawat can be configured, disabled and enabled again', (
    tester,
  ) async {
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: const MaterialApp(home: RemindersScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('الإشعارات'));
    await tester.pumpAndSettle();

    Finder tile() =>
        find.widgetWithText(SwitchListTile, 'تذكير الصلاة على النبي وعلى آله');
    expect(tester.widget<SwitchListTile>(tile()).value, isFalse);
    await tester.tap(tile());
    await tester.pumpAndSettle();
    expect(find.text('مرة واحدة'), findsOneWidget);
    expect(find.text('تكرار'), findsOneWidget);
    expect(find.text('قراءة الصيغة بصوت'), findsOneWidget);
    expect(find.text('استمع للتسجيل'), findsOneWidget);
    expect(find.text('إيقاف الاستماع'), findsNothing);
    await tester.tap(find.text('تكرار'));
    await tester.pumpAndSettle();
    expect(find.text('الفاصل بين التذكيرات'), findsOneWidget);
    final intervals = tester
        .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
        .items!
        .map((option) => option.value);
    expect(intervals, [5, 10, 15, 20, 25, 30, 0]);
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    final shortestInterval = find.text('كل ٥ دقائق');
    await tester.scrollUntilVisible(
      shortestInterval,
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(shortestInterval.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('تعديل التذكير'), findsOneWidget);
    expect(find.textContaining('كل ٥ دقائق'), findsOneWidget);
    expect(find.textContaining('نغمة الإشعارات'), findsOneWidget);
    expect(UserDataStore.instance.reminders.single.intervalMinutes, 5);
    expect(UserDataStore.instance.reminders.single.id, salawatReminderId);
    await tester.tap(tile());
    await tester.pumpAndSettle();
    expect(UserDataStore.instance.reminders.single.isEnabled, isFalse);
    await tester.tap(tile());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدة مخصصة بالدقائق').last);
    await tester.pumpAndSettle();
    final customInterval = find.byType(TextField);
    await tester.enterText(customInterval, '١٤٤١');
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(UserDataStore.instance.reminders.single.isEnabled, isTrue);
    expect(UserDataStore.instance.reminders.single.intervalMinutes, 1441);
  });

  test('Salawat uses the normal notification tone when recitation is off', () {
    final service = LocalReminderService.instance;
    final regular = service.salawatNotificationDetails(false, 'Salawat');
    expect(
      regular.android!.channelId,
      LocalReminderService.notificationChannelId,
    );
    expect(regular.android!.playSound, isTrue);
    expect(regular.android!.sound, isNull);
    expect(regular.iOS!.presentSound, isTrue);
    expect(regular.macOS!.presentSound, isTrue);

    final recited = service.salawatNotificationDetails(true, 'Salawat');
    expect(recited.android!.channelId, 'salawat_read_aloud');
    expect(recited.android!.playSound, isTrue);
    expect(
      (recited.android!.sound as RawResourceAndroidNotificationSound).sound,
      'salawat_reminder',
    );
  });
}
