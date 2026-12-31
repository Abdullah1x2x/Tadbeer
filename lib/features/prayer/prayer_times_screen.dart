import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/localization.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/theme/theme.dart';
import '../../data/storage/user_data_store.dart';
import '../onboarding/tour/section_guide.dart';
import '../qibla/qibla_location.dart';
import '../qibla/qibla_screen.dart';
import '../reminders/local_reminder_service.dart';
import 'prayer_schedule.dart';

String _methodLabel(AppStrings l10n, PrayerMethod method) => switch (method) {
  PrayerMethod.ummAlQura => l10n.prayerMethodMakkah,
  PrayerMethod.egyptian => l10n.prayerMethodEgypt,
  PrayerMethod.turkiye => l10n.prayerMethodTurkiye,
  PrayerMethod.singapore => l10n.prayerMethodSingapore,
  PrayerMethod.karachi => l10n.prayerMethodKarachi,
  PrayerMethod.northAmerica => l10n.prayerMethodNorthAmerica,
  PrayerMethod.muslimWorldLeague => l10n.prayerMethodLeague,
  PrayerMethod.jafari => l10n.prayerMethodJafari,
  PrayerMethod.tehran => l10n.prayerMethodTehran,
};

String _time(BuildContext context, DateTime at) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(at));

String _remaining(AppStrings l10n, DateTime now, DateTime at) {
  final minutes = (at.difference(now).inSeconds / 60).ceil().clamp(0, 1440);
  return l10n.prayerRemaining(
    l10n.digits(minutes ~/ 60),
    l10n.digits((minutes % 60).toString().padLeft(2, '0')),
  );
}

String _compactRemaining(AppStrings l10n, DateTime now, DateTime at) {
  final minutes = (at.difference(now).inSeconds / 60).ceil().clamp(0, 1440);
  final hours = minutes ~/ 60;
  final remainder = minutes % 60;
  if (hours == 0) {
    return l10n.prayerRemainingMinutes(minutes, l10n.digits(minutes));
  }
  return l10n.prayerRemainingHours(l10n.digits(hours), l10n.digits(remainder));
}

(PrayerSlot, DateTime)? _next(PrayerPreferences? settings, DateTime now) {
  if (settings == null) return null;
  try {
    return PrayerSchedule.next(settings, now);
  } catch (_) {
    return null;
  }
}

class _PrayerClock extends StatefulWidget {
  const _PrayerClock({required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<_PrayerClock> createState() => _PrayerClockState();
}

class _PrayerClockState extends State<_PrayerClock> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    UserDataStore.instance.addListener(_updateTimer);
    _updateTimer();
  }

  void _updateTimer() {
    if (PrayerPreferences.read() == null) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(const Duration(seconds: 15), (_) {
        if (mounted && TickerMode.valuesOf(context).enabled) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    UserDataStore.instance.removeListener(_updateTimer);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: UserDataStore.instance,
    builder: (context, _) => widget.builder(context, DateTime.now()),
  );
}

class HomePrayerStrip extends StatelessWidget {
  const HomePrayerStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return _PrayerClock(
      builder: (context, now) {
        final l10n = context.l10n;
        final settings = PrayerPreferences.read();
        final next = _next(settings, now);
        double? progress;
        if (settings != null && next != null) {
          try {
            progress = PrayerSchedule.progressUntil(settings, now, next.$2);
          } catch (_) {}
        }
        final accent = AppColors.accentGold(context);
        final textTheme = Theme.of(context).textTheme;
        final place = settings?.place;
        final showEstimate =
            next != null &&
            settings != null &&
            PrayerSchedule.mayUseHighLatitudeEstimate(settings);
        return Material(
          color: accent.withValues(alpha: 0.11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: accent.withValues(alpha: 0.3)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const PrayerTimesScreen()),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        next?.$1 == PrayerSlot.isha ||
                                next?.$1 == PrayerSlot.fajr
                            ? AppIcons.moonStars
                            : AppIcons.sun,
                        color: accent,
                        size: 21,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              next == null
                                  ? (settings == null
                                        ? l10n.prayerSetCity
                                        : l10n.prayerTimes)
                                  : '${next.$1.label(l10n)} · ${_time(context, next.$2)}',
                              style: next == null
                                  ? textTheme.labelLarge
                                  : textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (showEstimate)
                              Text(
                                l10n.prayerMayBeEstimated,
                                style: textTheme.labelSmall,
                              ),
                            if (place != null)
                              _HomePrayerLocation(
                                key: ValueKey((
                                  place.name,
                                  place.arabicName,
                                  place.latitude,
                                  place.longitude,
                                  place.zone,
                                )),
                                place: place,
                              ),
                          ],
                        ),
                      ),
                      if (next != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _compactRemaining(l10n, now, next.$2),
                            style: textTheme.labelMedium,
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      const SizedBox(width: 4),
                      const Icon(AppIcons.caretRight, size: 15),
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 4),
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 2,
                        borderRadius: BorderRadius.circular(3),
                        color: accent,
                        backgroundColor: accent.withValues(alpha: .15),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomePrayerLocation extends StatefulWidget {
  const _HomePrayerLocation({super.key, required this.place});

  final PrayerPlace place;

  @override
  State<_HomePrayerLocation> createState() => _HomePrayerLocationState();
}

class _HomePrayerLocationState extends State<_HomePrayerLocation> {
  @override
  void initState() {
    super.initState();
    final place = widget.place;
    if (place.name.isEmpty) unawaited(_saveNearbyCity(place));
  }

  Future<void> _saveNearbyCity(PrayerPlace place) async {
    final city = await PrayerCities.nearby(place.latitude, place.longitude);
    if (!mounted || city == null) return;

    final current = PrayerPreferences.read();
    if (current == null ||
        current.place.name.isNotEmpty ||
        current.place.latitude != place.latitude ||
        current.place.longitude != place.longitude ||
        current.place.zone != place.zone) {
      return;
    }

    await current
        .copyWith(
          place: PrayerPlace(
            name: city.name,
            arabicName: city.arabicName,
            country: current.place.country,
            latitude: place.latitude,
            longitude: place.longitude,
            zone: place.zone,
          ),
        )
        .save();
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!;
    return Text(
      widget.place.name.isEmpty ? ' ' : widget.place.label(context.l10n),
      style: style,
      strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  int _dayOffset = 0;

  Future<void> _choosePlace() async {
    final place = await showModalBottomSheet<PrayerPlace>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PrayerPlacePicker(),
    );
    if (!mounted || place == null) return;
    try {
      PrayerSchedule.zone(place.zone);
    } catch (_) {
      _locationError();
      return;
    }
    setState(() => _dayOffset = 0);
    final current = PrayerPreferences.read();
    final samePlace =
        current != null &&
        current.place.latitude == place.latitude &&
        current.place.longitude == place.longitude &&
        current.place.zone == place.zone;
    final updated = samePlace
        ? current.copyWith(place: place.name.isEmpty ? current.place : place)
        : PrayerPreferences(
            place,
            PrayerMethod.suggested(place.country, place.zone),
            notificationsEnabled: current?.notificationsEnabled ?? true,
          );
    await _savePreferences(updated, requestPermission: current == null);
  }

  void _locationError() => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(context.l10n.prayerLocationFailed)));

  Future<void> _settings(PrayerPreferences settings, DateTime now) async {
    final result = await showModalBottomSheet<PrayerPreferences>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PrayerSettingsSheet(settings: settings, now: now),
    );
    if (result != null && mounted) await _savePreferences(result);
  }

  Future<void> _savePreferences(
    PrayerPreferences settings, {
    bool requestPermission = false,
  }) async {
    await settings.save();
    final service = LocalReminderService.instance;
    if (settings.notificationsEnabled && requestPermission) {
      final allowed = await service.requestPermissions();
      if (!allowed && mounted) {
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.prayerNotificationsPermission),
            action: SnackBarAction(
              label: l10n.prayerNotificationSettings,
              onPressed: () => service.openSystemSettings(notifications: true),
            ),
          ),
        );
      }
    }
    await service.syncPrayerNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Directionality(
      textDirection: context.currentLanguage.direction,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.prayerTimes),
          actions: [
            IconButton(
              tooltip: l10n.qibla,
              icon: const Icon(AppIcons.compass),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const QiblaScreen()),
              ),
            ),
            const GuideButton(topic: GuideTopic.prayerTimes),
          ],
        ),
        body: _PrayerClock(
          builder: (context, now) {
            final settings = PrayerPreferences.read();
            if (settings == null) {
              return Center(
                child: FilledButton.icon(
                  icon: const Icon(AppIcons.sun),
                  label: Text(l10n.prayerSetCity),
                  onPressed: _choosePlace,
                ),
              );
            }
            final next = _next(settings, now);
            DateTime? day;
            Map<PrayerSlot, DateTime> times = const {};
            var adjustmentsSkipped = false;
            final showEstimate = PrayerSchedule.mayUseHighLatitudeEstimate(
              settings,
            );
            try {
              final local = PrayerSchedule.dateOf(settings, now);
              day = tz.TZDateTime(
                local.location,
                local.year,
                local.month,
                local.day + _dayOffset,
              );
              final schedule = PrayerSchedule.daySchedule(settings, day);
              times = schedule.times;
              adjustmentsSkipped = schedule.adjustmentsSkipped;
            } catch (_) {}
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(settings.place.label(l10n)),
                  trailing: TextButton(
                    onPressed: _choosePlace,
                    child: Text(l10n.prayerChangeCity),
                  ),
                ),
                if (next != null)
                  _NextPrayerCard(
                    next: next,
                    now: now,
                    showEstimate: showEstimate,
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.prayerPreviousDay,
                      onPressed: () => setState(() => _dayOffset--),
                      icon: const Icon(AppIcons.caretLeft),
                    ),
                    Expanded(
                      child: Text(
                        _dayOffset == 0
                            ? l10n.prayerToday
                            : day == null
                            ? ''
                            : MaterialLocalizations.of(context)
                                  .formatFullDate(day),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.prayerNextDay,
                      onPressed: () => setState(() => _dayOffset++),
                      icon: const Icon(AppIcons.caretRight),
                    ),
                  ],
                ),
                if (times.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.prayerTimesUnavailable,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (final slot in PrayerSlot.values)
                          ListTile(
                            selected:
                                next?.$1 == slot && next?.$2 == times[slot],
                            selectedTileColor: AppColors.accentGold(context)
                                .withValues(alpha: .14),
                            title: Text(slot.label(l10n)),
                            trailing: Text(
                              times[slot] == null
                                  ? '—'
                                  : _time(context, times[slot]!),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (adjustmentsSkipped)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(l10n.prayerAdjustmentsSkipped),
                  ),
                if (times.isNotEmpty && showEstimate)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      l10n.prayerEstimatedNotice,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (LocalReminderService.supportsPrayerNotifications)
                  SwitchListTile(
                    secondary: const Icon(AppIcons.bell),
                    title: Text(l10n.prayerNotifications),
                    subtitle: Text(l10n.prayerNotificationsHelp),
                    value: settings.notificationsEnabled,
                    onChanged: (value) => _savePreferences(
                      settings.copyWith(notificationsEnabled: value),
                      requestPermission: value,
                    ),
                  ),
                if (defaultTargetPlatform == TargetPlatform.android &&
                    settings.notificationsEnabled)
                  ListTile(
                    title: Text(l10n.prayerExactNotifications),
                    subtitle: Text(l10n.prayerExactNotificationsHelp),
                    onTap: LocalReminderService.instance.requestExactAlarms,
                  ),
                ListTile(
                  leading: const Icon(AppIcons.gearFill),
                  title: Text(l10n.prayerSettings),
                  trailing: const Icon(AppIcons.caretRight),
                  onTap: () => _settings(settings, now),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({
    required this.next,
    required this.now,
    required this.showEstimate,
  });

  final (PrayerSlot, DateTime) next;
  final DateTime now;
  final bool showEstimate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final night = next.$1 == PrayerSlot.isha || next.$1 == PrayerSlot.fajr;
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: colors.primaryContainer,
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.prayerUpcoming,
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
                const SizedBox(height: 6),
                Text(
                  next.$1.label(l10n),
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _time(context, next.$2),
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 23,
                  ),
                ),
                if (showEstimate)
                  Text(
                    l10n.prayerMayBeEstimated,
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                const SizedBox(height: 10),
                Text(
                  _remaining(l10n, now, next.$2),
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
              ],
            ),
          ),
          Icon(
            night ? AppIcons.moonStars : AppIcons.sun,
            color: colors.onPrimaryContainer,
            size: 60,
          ),
        ],
      ),
    );
  }
}

class _PrayerPlacePicker extends StatefulWidget {
  const _PrayerPlacePicker();

  @override
  State<_PrayerPlacePicker> createState() => _PrayerPlacePickerState();
}

class _PrayerPlacePickerState extends State<_PrayerPlacePicker> {
  late final Future<List<PrayerPlace>> _cities = PrayerCities.load();
  String _query = '';
  bool _locating = false;
  bool _locationFailed = false;

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationFailed = false;
    });
    try {
      final fix = await const QiblaLocator().locate();
      if (fix is QiblaLocated) {
        final zone = (await FlutterTimezone.getLocalTimezone()).identifier;
        PrayerSchedule.zone(zone);
        final city = await PrayerCities.nearby(fix.latitude, fix.longitude);
        if (!mounted) return;
        Navigator.pop(
          context,
          PrayerPlace(
            name: city?.name ?? '',
            arabicName: city?.arabicName ?? '',
            country: city?.country ?? '',
            latitude: fix.latitude,
            longitude: fix.longitude,
            zone: zone,
          ),
        );
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _locating = false;
      _locationFailed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Directionality(
      textDirection: context.currentLanguage.direction,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: FractionallySizedBox(
            heightFactor: .8,
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: l10n.prayerSearchCity,
                    prefixIcon: const Icon(AppIcons.magnifyingGlass),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                TextButton.icon(
                  onPressed: _locating ? null : _locate,
                  icon: const Icon(Icons.my_location),
                  label: Text(
                    _locating ? l10n.prayerLocating : l10n.prayerUseLocation,
                  ),
                ),
                if (_locationFailed) Text(l10n.prayerLocationFailed),
                Expanded(
                  child: FutureBuilder<List<PrayerPlace>>(
                    future: _cities,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(l10n.prayerCitiesUnavailable),
                        );
                      }
                      final cities = snapshot.data;
                      if (cities == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final matches = PrayerCities.search(
                        cities,
                        _query,
                      ).toList();
                      if (matches.isEmpty) {
                        return Center(child: Text(l10n.noSearchResults));
                      }
                      return ListView.builder(
                        itemCount: matches.length,
                        itemBuilder: (context, index) {
                          final city = matches[index];
                          return ListTile(
                            title: Text(city.label(l10n)),
                            subtitle: Text('${city.country} · ${city.zone}'),
                            onTap: () => Navigator.pop(context, city),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrayerSettingsSheet extends StatefulWidget {
  const _PrayerSettingsSheet({required this.settings, required this.now});

  final PrayerPreferences settings;
  final DateTime now;

  @override
  State<_PrayerSettingsSheet> createState() => _PrayerSettingsSheetState();
}

class _PrayerSettingsSheetState extends State<_PrayerSettingsSheet> {
  late PrayerPreferences _settings = widget.settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Map<PrayerSlot, tz.TZDateTime> calculated = const {};
    var invalidAdjustments = false;
    try {
      final day = PrayerSchedule.dateOf(_settings, widget.now);
      calculated = PrayerSchedule.forDay(
        _settings.copyWith(adjustments: const {}),
        day,
      );
      if (_settings.adjustments.isNotEmpty) {
        invalidAdjustments = PrayerSchedule.daySchedule(
          _settings,
          day,
        ).adjustmentsSkipped;
      }
    } catch (_) {}
    return Directionality(
      textDirection: context.currentLanguage.direction,
      child: SafeArea(
        child: FractionallySizedBox(
          heightFactor: .8,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            children: [
              ExpansionTile(
                title: Text(l10n.prayerMinuteAdjustment),
                subtitle: Text(l10n.prayerAdjustmentHelp),
                children: [
                  for (final slot in PrayerSlot.values)
                    _adjustmentTile(context, slot, calculated[slot]),
                ],
              ),
              ExpansionTile(
                title: Text(l10n.prayerAdvanced),
                childrenPadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                children: [
                  Text(l10n.prayerCalculationHelp),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PrayerMethod>(
                    initialValue: _settings.method,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.prayerCalculation,
                    ),
                    items: [
                      for (final method in PrayerMethod.values)
                        DropdownMenuItem(
                          value: method,
                          child: Text(_methodLabel(l10n, method)),
                        ),
                    ],
                    onChanged: (value) => setState(
                      () => _settings = _settings.copyWith(method: value),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(l10n.prayerHanafiAsr),
                    subtitle: Text(l10n.prayerHanafiHelp),
                    value: _settings.hanafi,
                    onChanged: (value) => setState(
                      () => _settings = _settings.copyWith(hanafi: value),
                    ),
                  ),
                  if (_settings.place.latitude.abs() >= 60)
                    SwitchListTile(
                      title: Text(l10n.prayerPolarEstimate),
                      subtitle: Text(l10n.prayerPolarHelp),
                      value: _settings.estimatePolar,
                      onChanged: (value) => setState(
                        () => _settings = _settings.copyWith(
                          estimatePolar: value,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (invalidAdjustments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l10n.prayerAdjustmentsInvalid),
                ),
              FilledButton(
                onPressed: invalidAdjustments
                    ? null
                    : () => Navigator.pop(context, _settings),
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _adjustmentTile(
    BuildContext context,
    PrayerSlot slot,
    tz.TZDateTime? base,
  ) {
    final l10n = context.l10n;
    final offset = _settings.adjustments[slot] ?? 0;
    final adjusted = base?.add(Duration(minutes: offset));
    return ListTile(
      title: Text(slot.label(l10n)),
      subtitle: Text(
        base == null
            ? l10n.prayerTimesUnavailable
            : offset == 0
            ? l10n.prayerCalculatedTime(_time(context, base))
            : l10n.prayerAdjustedTime(
                _time(context, base),
                _time(context, adjusted!),
                l10n.digits(offset > 0 ? '+$offset' : offset),
              ),
      ),
      trailing: offset == 0
          ? const Icon(Icons.edit_outlined)
          : IconButton(
              tooltip: l10n.prayerResetAdjustment,
              onPressed: () => _setOffset(slot, 0),
              icon: const Icon(Icons.restore),
            ),
      enabled: base != null || offset != 0,
      onTap: base == null ? null : () => _pickTime(slot, base, adjusted!),
    );
  }

  Future<void> _pickTime(
    PrayerSlot slot,
    tz.TZDateTime base,
    DateTime adjusted,
  ) async {
    final l10n = context.l10n;
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(adjusted),
      helpText: slot.label(l10n),
    );
    if (!mounted || selected == null) return;

    final difference =
        selected.hour * 60 + selected.minute - (base.hour * 60 + base.minute);
    final clockOffset = (difference + 720) % 1440 - 720;
    final target = tz.TZDateTime(
      base.location,
      base.year,
      base.month,
      base.day,
      base.hour,
      base.minute + clockOffset,
      base.second,
      base.millisecond,
      base.microsecond,
    );
    final offset = target.difference(base).inMinutes;
    final error = TimeOfDay.fromDateTime(target) != selected
        ? l10n.prayerAdjustmentInvalidTime
        : offset.abs() > 120
        ? l10n.prayerAdjustmentLimit
        : null;
    if (error != null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(error),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        ),
      );
      return;
    }
    _setOffset(slot, offset);
  }

  void _setOffset(PrayerSlot slot, int offset) => setState(() {
    final adjustments = Map<PrayerSlot, int>.of(_settings.adjustments);
    if (offset == 0) {
      adjustments.remove(slot);
    } else {
      adjustments[slot] = offset;
    }
    _settings = _settings.copyWith(adjustments: adjustments);
  });
}
