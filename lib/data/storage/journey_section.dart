part of 'user_data_store.dart';

/// قسم رحلة القراءة والختمة.
mixin _JourneySection on _StoreState {
  bool get readingNotStarted =>
      _journey.totalPages == 0 && readingPosition.page == 1;

  Future<void> recordPageRead(
    int page, {
    DateTime? now,
    bool khatma = false,
    int elapsed = 0,
  }) async {
    if (page < 1 || page > mushafPageCount) return;
    final at = now ?? DateTime.now();
    final already = _journey.dailyPages[dayKey(at)]?.contains(page) ?? false;
    if (already && (!khatma || (_journey.plan?.hasRead(page) ?? true))) return;
    await _saveJourney(
      _journey.recordPage(page, at, khatma: khatma, elapsed: elapsed),
    );
  }

  Future<void> saveReader(bool khatma, Map<String, dynamic> changes) async {
    final key = khatma ? 'khatma_reader' : 'normal_reader';
    final data = {...featureState(key), ...changes};
    _featureState[key] = data;
    await UserDatabase.instance.saveAppState(key, data);
  }

  int get khatmaPage =>
      (featureState('khatma_reader')['page'] as int? ??
              _journey.plan?.currentPage ??
              1)
          .clamp(1, 604);
  Future<void> startKhatma(int days, {int startPage = 1}) async {
    await saveFeatureState('khatma_reader', {});
    await _saveJourney(
      _journey.startPlan(days, DateTime.now(), startPage: startPage),
    );
  }

  Future<void> moveKhatmaTo(int page) async {
    await saveFeatureState('khatma_reader', {});
    await _saveJourney(_journey.moveKhatmaTo(page, DateTime.now()));
  }

  Future<void> completeTodayPortion() async {
    await saveFeatureState('khatma_reader', {});
    await _saveJourney(_journey.completePortion(DateTime.now()));
  }

  Future<void> configureKhatma({
    required bool catchUp,
    required List<int> weights,
    required bool alerts,
  }) => _saveJourney(
    _journey.configure(catchUp: catchUp, weights: weights, alerts: alerts),
  );

  /// يسجّل يوماً فيه تدبر أو حفظ في السلسلة.
  @override
  Future<void> markActiveDay({DateTime? now}) async {
    final next = _journey.markActive(now ?? DateTime.now());
    if (!identical(next, _journey)) await _saveJourney(next);
  }

  /// يلغي الختمة، ويبقى سجل القراءة.
  Future<void> cancelKhatma() => _saveJourney(_journey.cancelPlan());

  Future<void> _saveJourney(ReadingJourney journey) async {
    final hadPlan = _journey.plan != null;
    _journey = journey;
    ReminderItem? disabledPortion;
    if (hadPlan && journey.plan == null) {
      final idx = _reminders.indexWhere((r) => r.id == 'khatma_daily_portion');
      if (idx != -1 && _reminders[idx].isEnabled) {
        disabledPortion = _reminders[idx].copyWith(isEnabled: false);
        _reminders[idx] = disabledPortion;
      }
    }
    notifyListeners();
    final userDb = UserDatabase.instance;
    await userDb.saveAppState(_journeyKey, journey.toJson());
    if (disabledPortion != null && userDb.isOpen) {
      await userDb.insertOrUpdateReminder(disabledPortion);
    }
  }
}
