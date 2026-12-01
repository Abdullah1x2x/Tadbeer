import 'dart:convert';
import 'dart:io';

import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as tz;

import '../../app/localization.dart';
import '../../core/utils/arabic_search_normalizer.dart';
import '../../data/storage/user_data_store.dart';

enum PrayerSlot {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  static const prayers = {fajr, dhuhr, asr, maghrib, isha};

  String label(AppStrings l10n) => switch (this) {
    fajr => l10n.prayerFajr,
    sunrise => l10n.prayerSunrise,
    dhuhr => l10n.prayerDhuhr,
    asr => l10n.prayerAsr,
    maghrib => l10n.prayerMaghrib,
    isha => l10n.prayerIsha,
  };
}

enum PrayerMethod {
  ummAlQura,
  egyptian,
  turkiye,
  singapore,
  karachi,
  northAmerica,
  muslimWorldLeague,
  jafari,
  tehran;

  adhan.CalculationParameters parameters() => switch (this) {
    ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
    egyptian => adhan.CalculationMethodParameters.egyptian(),
    turkiye => adhan.CalculationMethodParameters.turkiye(),
    singapore => adhan.CalculationMethodParameters.singapore(),
    karachi => adhan.CalculationMethodParameters.karachi(),
    northAmerica => adhan.CalculationMethodParameters.northAmerica(),
    muslimWorldLeague => adhan.CalculationMethodParameters.muslimWorldLeague(),
    jafari => adhan.CalculationMethodParameters.jafari(),
    tehran => adhan.CalculationMethodParameters.tehran(),
  };

  static PrayerMethod suggested(String country, String zone) =>
      switch ((country, zone)) {
        ('SA', _) || (_, 'Asia/Riyadh') => ummAlQura,
        ('EG', _) || (_, 'Africa/Cairo') => egyptian,
        ('TR', _) || (_, 'Europe/Istanbul') => turkiye,
        ('SG', _) || (_, 'Asia/Singapore') => singapore,
        ('IR', _) || (_, 'Asia/Tehran') => tehran,
        _ => muslimWorldLeague,
      };
}

class PrayerPlace {
  const PrayerPlace({
    required this.name,
    required this.arabicName,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.zone,
    this.searchText = '',
  });

  final String name;
  final String arabicName;
  final String country;
  final double latitude;
  final double longitude;
  final String zone;
  final String searchText;

  String label(AppStrings l10n) => name.isEmpty
      ? l10n.prayerMyLocation
      : l10n.isArabic && arabicName.isNotEmpty
      ? arabicName
      : name;
}

class PrayerCities {
  static Future<List<PrayerPlace>>? _loading;

  static Future<List<PrayerPlace>> load() => _loading ??= _load();

  static Future<List<PrayerPlace>> _load() async {
    try {
      final bytes = await rootBundle.load('assets/prayer/cities.json.gz');
      return await compute(_decode, bytes.buffer.asUint8List());
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  static List<PrayerPlace> _decode(Uint8List bytes) {
    final rows = jsonDecode(utf8.decode(gzip.decode(bytes))) as List;
    return [
      for (final row in rows.cast<List>())
        PrayerPlace(
          name: row[1] as String,
          arabicName: row[3] as String,
          country: row[4] as String,
          latitude: (row[5] as num).toDouble(),
          longitude: (row[6] as num).toDouble(),
          zone: row[7] as String,
          searchText: ArabicSearchNormalizer.normalize(
            '${row[1]} ${row[2]} ${row[3]} ${row[4]}'.toLowerCase(),
          ),
        ),
    ];
  }

  static PrayerPlace? nearest(
    Iterable<PrayerPlace> cities,
    double latitude,
    double longitude,
  ) {
    PrayerPlace? result;
    var nearestDistance = 30000.0;
    for (final city in cities) {
      final distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        city.latitude,
        city.longitude,
      );
      if (distance < nearestDistance) {
        nearestDistance = distance;
        result = city;
      }
    }
    return result;
  }

  static Future<PrayerPlace?> nearby(double latitude, double longitude) async {
    try {
      return nearest(await load(), latitude, longitude);
    } catch (_) {
      return null;
    }
  }

  static Iterable<PrayerPlace> search(List<PrayerPlace> cities, String text) {
    final query = ArabicSearchNormalizer.normalize(text.trim().toLowerCase());
    if (query.isEmpty) return cities.take(35);
    return cities.where((city) => city.searchText.contains(query)).take(60);
  }
}

class PrayerPreferences {
  const PrayerPreferences(
    this.place,
    this.method, {
    this.hanafi = false,
    this.estimatePolar = false,
    this.adjustments = const {},
    this.notificationsEnabled = true,
  });

  static const _key = 'prayer_times';

  final PrayerPlace place;
  final PrayerMethod method;
  final bool hanafi;
  final bool estimatePolar;
  final Map<PrayerSlot, int> adjustments;
  final bool notificationsEnabled;

  static PrayerPreferences? read() {
    final value = UserDataStore.instance.featureState(_key);
    final lat = value['latitude'];
    final lon = value['longitude'];
    final zone = value['zone'];
    if (lat is! num || lon is! num || zone is! String) return null;
    if (!lat.isFinite || lat.abs() > 90 || !lon.isFinite || lon.abs() > 180) {
      return null;
    }
    final place = PrayerPlace(
      name: value['name'] as String? ?? '',
      arabicName: value['arabicName'] as String? ?? '',
      country: value['country'] as String? ?? '',
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
      zone: zone,
    );
    final overrides = value['adjustments'];
    return PrayerPreferences(
      place,
      PrayerMethod.values.asNameMap()[value['method']] ??
          PrayerMethod.suggested(place.country, zone),
      hanafi: value['hanafi'] == true,
      estimatePolar: value['estimatePolar'] == true,
      notificationsEnabled: value['notificationsEnabled'] != false,
      adjustments: {
        for (final prayer in PrayerSlot.values)
          if (overrides is Map && overrides[prayer.name] is int)
            prayer: (overrides[prayer.name] as int).clamp(-120, 120),
      },
    );
  }

  Future<void> save() => UserDataStore.instance.saveFeatureState(_key, {
    'name': place.name,
    'arabicName': place.arabicName,
    'country': place.country,
    'latitude': place.latitude,
    'longitude': place.longitude,
    'zone': place.zone,
    'method': method.name,
    'hanafi': hanafi,
    'estimatePolar': estimatePolar,
    'notificationsEnabled': notificationsEnabled,
    'adjustments': {
      for (final entry in adjustments.entries) entry.key.name: entry.value,
    },
  });

  PrayerPreferences copyWith({
    PrayerPlace? place,
    PrayerMethod? method,
    bool? hanafi,
    bool? estimatePolar,
    Map<PrayerSlot, int>? adjustments,
    bool? notificationsEnabled,
  }) => PrayerPreferences(
    place ?? this.place,
    method ?? this.method,
    hanafi: hanafi ?? this.hanafi,
    estimatePolar: estimatePolar ?? this.estimatePolar,
    adjustments: adjustments ?? this.adjustments,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );
}

class PrayerSchedule {
  static tz.Location zone(String name) {
    if (tz.timeZoneDatabase.locations.isEmpty) {
      timezone_data.initializeTimeZones();
    }
    return tz.getLocation(name);
  }

  static tz.TZDateTime dateOf(PrayerPreferences settings, DateTime instant) =>
      tz.TZDateTime.from(instant, zone(settings.place.zone));

  static Map<PrayerSlot, tz.TZDateTime> forDay(
    PrayerPreferences settings,
    DateTime day,
  ) => daySchedule(settings, day).times;

  static ({Map<PrayerSlot, tz.TZDateTime> times, bool adjustmentsSkipped})
  daySchedule(PrayerPreferences settings, DateTime day) {
    final localZone = zone(settings.place.zone);
    final coordinates = adhan.Coordinates(
      settings.place.latitude,
      settings.place.longitude,
    );
    final parameters = settings.method.parameters()
      ..madhab = settings.hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi
      ..highLatitudeRule = adhan.HighLatitudeRule.recommended(coordinates)
      ..polarCircleResolution = settings.estimatePolar
          ? adhan.PolarCircleResolution.aqrabYaum
          : adhan.PolarCircleResolution.unresolved;
    final date = DateTime.utc(day.year, day.month, day.day);
    if (coordinates.latitude.abs() >= 60) {
      final solar = adhan.resolvePolarCircle(
        parameters.polarCircleResolution!,
        date,
        coordinates,
      );
      if (!solar.solarTime.hasSunriseAndSunset ||
          !solar.tomorrowSolarTime.hasSunriseAndSunset) {
        return (times: const {}, adjustmentsSkipped: false);
      }
    }
    final values = adhan.PrayerTimes(
      coordinates: coordinates,
      date: date,
      calculationParameters: parameters,
    );
    final times = <PrayerSlot, DateTime>{
      PrayerSlot.fajr: values.fajr,
      PrayerSlot.sunrise: values.sunrise,
      PrayerSlot.dhuhr: values.dhuhr,
      PrayerSlot.asr: values.asr,
      PrayerSlot.maghrib: values.maghrib,
      PrayerSlot.isha: values.isha,
    };
    final adjusted = [
      for (final slot in PrayerSlot.values)
        times[slot]!.add(Duration(minutes: settings.adjustments[slot] ?? 0)),
    ];
    final invalid =
        settings.adjustments.values.any((minutes) => minutes != 0) &&
        (!adjusted[PrayerSlot.fajr.index].isBefore(values.sunrise) ||
            adjusted[PrayerSlot.maghrib.index].isBefore(values.sunset) ||
            Iterable<int>.generate(adjusted.length - 1)
                .any((i) => !adjusted[i].isBefore(adjusted[i + 1])));
    return (
      times: {
        for (final slot in PrayerSlot.values)
          slot: tz.TZDateTime.from(
            invalid ? times[slot]! : adjusted[slot.index],
            localZone,
          ),
      },
      adjustmentsSkipped: invalid,
    );
  }

  static bool mayUseHighLatitudeEstimate(PrayerPreferences settings) =>
      settings.place.latitude.abs() >= 48;

  static List<(PrayerSlot, tz.TZDateTime)> upcomingNotifications(
    PrayerPreferences settings,
    DateTime now, {
    required int days,
  }) {
    if (!settings.notificationsEnabled) {
      return const [];
    }
    final today = dateOf(settings, now);
    return [
      for (var offset = -1; offset < days; offset++)
        for (final entry in forDay(
          settings,
          DateTime.utc(today.year, today.month, today.day + offset),
        ).entries)
          if (PrayerSlot.prayers.contains(entry.key) &&
              entry.value.isAfter(now))
            (entry.key, entry.value),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
  }

  static double? progressUntil(
    PrayerPreferences settings,
    DateTime now,
    DateTime next,
  ) {
    final today = dateOf(settings, now);
    final yesterday = tz.TZDateTime(
      today.location,
      today.year,
      today.month,
      today.day - 1,
    );
    DateTime? previous;
    for (final day in [yesterday, today]) {
      for (final entry in forDay(settings, day).entries) {
        final value = entry.value;
        if (entry.key == PrayerSlot.sunrise || value.isAfter(now)) continue;
        if (previous == null || value.isAfter(previous)) previous = value;
      }
    }
    if (previous == null) return null;
    final interval = next.difference(previous).inSeconds;
    return interval <= 0
        ? null
        : (now.difference(previous).inSeconds / interval).clamp(0.0, 1.0);
  }

  static (PrayerSlot, DateTime)? next(
    PrayerPreferences settings,
    DateTime now,
  ) {
    final today = dateOf(settings, now);
    final tomorrow = tz.TZDateTime(
      today.location,
      today.year,
      today.month,
      today.day + 1,
    );
    final yesterday = tz.TZDateTime(
      today.location,
      today.year,
      today.month,
      today.day - 1,
    );
    final candidates = [
      for (final day in [yesterday, today, tomorrow])
        for (final entry in forDay(settings, day).entries)
          if (entry.key != PrayerSlot.sunrise && entry.value.isAfter(now))
            (entry.key, entry.value),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return candidates.firstOrNull;
  }
}
