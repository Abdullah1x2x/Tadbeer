import 'package:tadbeer/data/models/reading_journey.dart';
import 'package:tadbeer/features/journey/portion_reminder.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tadbeer/features/qibla/qibla_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/prayer/prayer_times_screen.dart';
import 'package:tadbeer/features/prayer/prayer_schedule.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const riyadh = PrayerPreferences(
    PrayerPlace(
      name: 'Riyadh',
      arabicName: 'الرياض',
      country: 'SA',
      latitude: 24.68773,
      longitude: 46.72185,
      zone: 'Asia/Riyadh',
    ),
    PrayerMethod.ummAlQura,
  );

  test(
    'khatma notices follow selected prayers by ten minutes independently',
    () {
      final day = DateTime.utc(2026, 10, 12);
      final journey = const ReadingJourney().startPlan(30, day);
      final settings = riyadh.copyWith(notificationsEnabled: false);
      expect(prayerPortions(journey, settings, day, days: 1), isEmpty);
      final active = journey.configure(
        catchUp: false,
        weights: [0, 1, 0, 0, 0],
        alerts: true,
      );
      final notice = prayerPortions(active, settings, day, days: 1).single;
      expect(notice.$1, PrayerSlot.dhuhr);
      expect(
        notice.$2,
        PrayerSchedule.forDay(
          settings,
          day,
        )[PrayerSlot.dhuhr]!.add(const Duration(minutes: 10)),
      );
      expect(notice.$3, 21);
    },
  );
  test(
    'Riyadh matches the official calendar sample within city-level rounding',
    () {
      final times = PrayerSchedule.forDay(riyadh, DateTime.utc(2026, 10, 12));
      // King Fahd Qur'an Printing Complex, Riyadh calendar 1448, Oct 12.
      const officialMinutes = {
        PrayerSlot.fajr: 4 * 60 + 33,
        PrayerSlot.sunrise: 5 * 60 + 49,
        PrayerSlot.dhuhr: 11 * 60 + 40,
        PrayerSlot.asr: 15 * 60 + 1,
        PrayerSlot.maghrib: 17 * 60 + 30,
        PrayerSlot.isha: 19 * 60,
      };
      for (final entry in officialMinutes.entries) {
        final time = times[entry.key]!;
        expect(
          (time.hour * 60 + time.minute - entry.value).abs(),
          lessThanOrEqualTo(4),
          reason: entry.key.name,
        );
      }
    },
  );

  test(
    'Singapore calculation agrees with the MUIS sample within four minutes',
    () {
      const singapore = PrayerPreferences(
        PrayerPlace(
          name: 'Singapore',
          arabicName: 'سنغافورة',
          country: 'SG',
          latitude: 1.28967,
          longitude: 103.85007,
          zone: 'Asia/Singapore',
        ),
        PrayerMethod.singapore,
      );
      const officialMinutes = [344, 428, 790, 994, 1151, 1225];
      final times = PrayerSchedule.forDay(singapore, DateTime.utc(2026, 1, 1));
      for (final (index, prayer) in PrayerSlot.values.indexed) {
        final time = times[prayer]!;
        expect(
          (time.hour * 60 + time.minute - officialMinutes[index]).abs(),
          lessThanOrEqualTo(4),
          reason: prayer.name,
        );
      }
    },
  );

  test('unsafe adjustments do not replace the calculated prayer times', () {
    final date = DateTime.utc(2026, 3, 1);
    final baseline = PrayerSchedule.forDay(riyadh, date);
    for (final adjustments in [
      {PrayerSlot.fajr: 120},
      {PrayerSlot.fajr: 120, PrayerSlot.sunrise: 120},
      {PrayerSlot.maghrib: -60},
      {PrayerSlot.maghrib: 120},
    ]) {
      final result = PrayerSchedule.daySchedule(
        riyadh.copyWith(adjustments: adjustments),
        date,
      );
      expect(result.adjustmentsSkipped, isTrue, reason: '$adjustments');
      expect(result.times, baseline);
    }
    final result = PrayerSchedule.daySchedule(
      riyadh.copyWith(adjustments: {PrayerSlot.fajr: 3}),
      date,
    );
    expect(result.adjustmentsSkipped, isFalse);
    expect(
      result.times[PrayerSlot.fajr],
      baseline[PrayerSlot.fajr]!.add(const Duration(minutes: 3)),
    );
  });

  test(
    'prayer notifications are on by default and schedule only future prayers',
    () {
      final now = DateTime.utc(2026, 3, 1, 2);
      final notices = PrayerSchedule.upcomingNotifications(
        riyadh,
        now,
        days: 2,
      );
      expect(riyadh.notificationsEnabled, isTrue);
      expect(notices.map((notice) => notice.$1).toSet(), PrayerSlot.prayers);
      expect(notices.length, 9);
      expect(
        notices.every(
          (notice) => notice.$1 != PrayerSlot.sunrise && notice.$2.isAfter(now),
        ),
        isTrue,
      );
      expect(
        PrayerSchedule.upcomingNotifications(
          riyadh.copyWith(notificationsEnabled: false),
          now,
          days: 2,
        ),
        isEmpty,
      );
    },
  );

  test(
    'old per-prayer choices are ignored while the master setting is preserved',
    () async {
      addTearDown(() => UserDataStore.instance.resetAllData());
      final legacy = {
        'latitude': riyadh.place.latitude,
        'longitude': riyadh.place.longitude,
        'zone': riyadh.place.zone,
        'notificationPrayers': ['isha'],
      };
      await UserDataStore.instance.saveFeatureState('prayer_times', legacy);
      final restored = PrayerPreferences.read()!;
      expect(restored.notificationsEnabled, isTrue);
      final notices = PrayerSchedule.upcomingNotifications(
        restored,
        DateTime.utc(2026, 3, 1),
        days: 1,
      );
      expect(notices.map((notice) => notice.$1).toSet(), PrayerSlot.prayers);
      await UserDataStore.instance.saveFeatureState('prayer_times', {
        ...legacy,
        'notificationsEnabled': false,
      });
      expect(PrayerPreferences.read()!.notificationsEnabled, isFalse);
    },
  );

  test('after Isha the next prayer is Fajr in the chosen zone', () {
    final next = PrayerSchedule.next(riyadh, DateTime.utc(2026, 10, 12, 20));
    expect(next?.$1, PrayerSlot.fajr);
    expect(next?.$2.day, 13);
    expect(next?.$2.timeZoneOffset, const Duration(hours: 3));
  });

  test(
    "next prayer includes the previous day's Isha if it crosses midnight",
    () {
      const london = PrayerPreferences(
        PrayerPlace(
          name: 'London',
          arabicName: 'لندن',
          country: 'GB',
          latitude: 51.5072,
          longitude: -0.1276,
          zone: 'Europe/London',
        ),
        PrayerMethod.muslimWorldLeague,
        adjustments: {PrayerSlot.isha: 120},
      );
      final lateIsha = PrayerSchedule.forDay(
        london,
        DateTime.utc(2026, 6, 21),
      )[PrayerSlot.isha]!;
      expect(lateIsha.day, 22);
      final now = lateIsha.subtract(const Duration(minutes: 1));
      expect(PrayerSchedule.next(london, now), (PrayerSlot.isha, lateIsha));
    },
  );

  test('city daylight saving time does not modify the app time zone', () {
    const ny = PrayerPreferences(
      PrayerPlace(
        name: 'New York',
        arabicName: 'نيويورك',
        country: 'US',
        latitude: 40.7128,
        longitude: -74.006,
        zone: 'America/New_York',
      ),
      PrayerMethod.muslimWorldLeague,
    );
    tz.setLocalLocation(PrayerSchedule.zone('Asia/Riyadh'));
    final winter = PrayerSchedule.forDay(ny, DateTime.utc(2026, 3, 7));
    final summer = PrayerSchedule.forDay(ny, DateTime.utc(2026, 3, 8));
    expect(winter[PrayerSlot.dhuhr]?.timeZoneOffset, const Duration(hours: -5));
    expect(summer[PrayerSlot.dhuhr]?.timeZoneOffset, const Duration(hours: -4));
    expect(tz.local.name, 'Asia/Riyadh');
  });

  test('polar timings are withheld unless the user chooses an estimate', () {
    const tromso = PrayerPreferences(
      PrayerPlace(
        name: 'Tromsø',
        arabicName: '',
        country: 'NO',
        latitude: 69.6492,
        longitude: 18.9553,
        zone: 'Europe/Oslo',
      ),
      PrayerMethod.muslimWorldLeague,
    );
    final day = DateTime.utc(2026, 6, 21);
    expect(PrayerSchedule.forDay(tromso, day), isEmpty);
    expect(
      PrayerSchedule.forDay(tromso.copyWith(estimatePolar: true), day),
      hasLength(6),
    );
  });

  test('bundled city data supports Arabic and Latin search offline', () async {
    final cities = await PrayerCities.load();
    expect(cities.length, greaterThan(30000));
    expect(
      PrayerCities.search(
        cities,
        'الرياض',
      ).any((city) => city.zone == 'Asia/Riyadh'),
      isTrue,
    );
    expect(
      PrayerCities.search(
        cities,
        'tromso',
      ).any((city) => city.zone == 'Europe/Oslo'),
      isTrue,
    );
  });

  test('nearest city requires a match within 30 km', () {
    final cities = [riyadh.place];
    expect(PrayerCities.nearest(cities, 24.7, 46.72), riyadh.place);
    expect(PrayerCities.nearest(cities, 25.5, 46.72), isNull);
  });

  testWidgets(
    'the home strip keeps its height and saves the resolved GPS city',
    (tester) async {
      addTearDown(() => UserDataStore.instance.resetAllData());
      Future<void> saveGps(double latitude, double longitude) {
        return PrayerPreferences(
          PrayerPlace(
            name: '',
            arabicName: '',
            country: '',
            latitude: latitude,
            longitude: longitude,
            zone: 'Asia/Riyadh',
          ),
          PrayerMethod.egyptian,
          hanafi: true,
          adjustments: {PrayerSlot.fajr: 3},
        ).save();
      }

      await tester.runAsync(() async {
        await PrayerCities.load();
        await saveGps(24.68773, 46.72185);
      });
      final strip = find.byType(HomePrayerStrip);
      late double initialHeight;
      await tester.runAsync(() async {
        await tester.pumpWidget(
          AppLocalizationScope(
            currentLanguage: AppLanguage.arabic,
            strings: AppStrings(AppLanguage.arabic),
            onLanguageChanged: (_) {},
            child: const MaterialApp(
              home: Scaffold(
                body: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(width: 280, child: HomePrayerStrip()),
                ),
              ),
            ),
          ),
        );
        expect(find.text('الرياض'), findsNothing);
        initialHeight = tester.getSize(strip).height;
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pumpAndSettle();
      expect(find.text('الرياض'), findsOneWidget);
      expect(tester.getSize(strip).height, initialHeight);
      final saved = PrayerPreferences.read()!;
      expect(saved.place.arabicName, 'الرياض');
      expect(saved.place.latitude, 24.68773);
      expect(saved.place.longitude, 46.72185);
      expect(saved.place.zone, 'Asia/Riyadh');
      expect(saved.method, PrayerMethod.egyptian);
      expect(saved.hanafi, isTrue);
      expect(saved.adjustments, {PrayerSlot.fajr: 3});
      expect(find.textContaining('باقي '), findsOneWidget);
      expect(find.text('موقعي'), findsNothing);

      await tester.runAsync(() async {
        await saveGps(0, 0);
        await tester.pump();
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pumpAndSettle();
      expect(find.text('الرياض'), findsNothing);
      expect(find.text('موقعي'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('high latitude home times disclose the possible estimate', (
    tester,
  ) async {
    final stockholm = PrayerPreferences(
      const PrayerPlace(
        name: 'Stockholm',
        arabicName: 'ستوكهولم',
        country: 'SE',
        latitude: 59.3293,
        longitude: 18.0686,
        zone: 'Europe/Stockholm',
      ),
      PrayerMethod.muslimWorldLeague,
    );
    await tester.runAsync(stockholm.save);
    addTearDown(() => UserDataStore.instance.resetAllData());
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: const MaterialApp(home: Scaffold(body: HomePrayerStrip())),
      ),
    );
    expect(find.text('قد يكون الوقت تقديريًا'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('prayer notification controls start enabled and save changes', (
    tester,
  ) async {
    await tester.runAsync(riyadh.save);
    addTearDown(() => UserDataStore.instance.resetAllData());
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: const MaterialApp(home: PrayerTimesScreen()),
      ),
    );

    final master = find.widgetWithText(SwitchListTile, 'إشعارات الصلاة');
    await tester.scrollUntilVisible(
      master,
      180,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(master).value, isTrue);
    expect(find.byType(CheckboxListTile), findsNothing);
    await tester.tap(master);
    await tester.pumpAndSettle();
    expect(PrayerPreferences.read()!.notificationsEnabled, isFalse);
    expect(tester.widget<SwitchListTile>(master).value, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('prayer times opens the compass even before choosing a city', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('hemanthraj/flutter_compass'),
      (call) async => null,
    );
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: const MaterialApp(home: PrayerTimesScreen()),
      ),
    );
    await tester.tap(find.byTooltip('اتجاه القبلة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(QiblaScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the home strip opens the schedule for the saved city', (
    tester,
  ) async {
    await tester.runAsync(
      riyadh.copyWith(adjustments: {PrayerSlot.fajr: 3}).save,
    );
    addTearDown(() => UserDataStore.instance.resetAllData());
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: const MaterialApp(home: Scaffold(body: HomePrayerStrip())),
      ),
    );
    expect(find.text('الرياض'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.tap(find.text('الرياض'));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerTimesScreen), findsOneWidget);
    expect(find.text('مواقيت اليوم'), findsOneWidget);
    expect(find.text('الشروق'), findsOneWidget);
    final settings = find.text('إعدادات المواقيت');
    await tester.scrollUntilVisible(
      settings,
      160,
      scrollable: find.byType(Scrollable),
    );
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.text('أم القرى'), findsNothing);

    final advanced = find.text('خيارات متقدمة');
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    expect(find.text('أم القرى'), findsOneWidget);
    expect(find.text('طريقة العصر الحنفية'), findsOneWidget);
    await tester.tap(advanced);
    await tester.pumpAndSettle();

    await tester.tap(find.text('تعديل وقت الصلاة'));
    await tester.pumpAndSettle();
    final reset = find.byTooltip('العودة للوقت المحسوب');
    final fajr = find.ancestor(of: reset, matching: find.byType(ListTile));
    await tester.tap(fajr);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    final pickerContext = tester.element(find.byType(TimePickerDialog));
    final initial = tester
        .widget<TimePickerDialog>(find.byType(TimePickerDialog))
        .initialTime;
    final selected = (initial.hour * 60 + initial.minute + 2) % 1440;
    Navigator.of(pickerContext)
        .pop(TimeOfDay(hour: selected ~/ 60, minute: selected % 60));
    await tester.pumpAndSettle();
    expect(find.textContaining('+٥ دقيقة يوميًا'), findsOneWidget);
    expect(reset, findsOneWidget);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(reset, findsNothing);

    await tester.tap(find.text('تعديل وقت الصلاة'));
    await tester.pumpAndSettle();
    final save = find.text('حفظ');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(PrayerPreferences.read()?.adjustments, isEmpty);

    final customized = riyadh.copyWith(
      method: PrayerMethod.egyptian,
      hanafi: true,
      adjustments: {PrayerSlot.fajr: 3},
    );
    await tester.runAsync(customized.save);
    await tester.pumpAndSettle();
    final changeLocation = find.text(
      AppStrings(AppLanguage.arabic).prayerChangeCity,
    );
    await tester.scrollUntilVisible(
      changeLocation,
      -160,
      scrollable: find.byType(Scrollable),
    );
    await tester.tap(changeLocation);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final search = find.byType(TextField);
    Navigator.of(tester.element(search)).pop(riyadh.place);
    await tester.pumpAndSettle();
    final saved = PrayerPreferences.read()!;
    expect(saved.method, customized.method);
    expect(saved.hanafi, customized.hanafi);
    expect(saved.adjustments, customized.adjustments);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
