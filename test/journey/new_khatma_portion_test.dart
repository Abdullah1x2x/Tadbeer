import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/data/models/reading_journey.dart';

/// Today's portion is how far the khatma moved today, so the bar on the
/// journey page agrees with the khatma ring and the reading position.
void main() {
  final morning = DateTime(2026, 10, 26, 8);
  final evening = DateTime(2026, 10, 26, 20);
  final tomorrow = DateTime(2026, 10, 27, 9);

  ReadingJourney readPages(ReadingJourney j, Iterable<int> pages, DateTime at) {
    for (final p in pages) {
      j = j.recordPage(p, at);
    }
    return j;
  }

  test('a new khatma starts today with an empty portion', () {
    var journey = readPages(const ReadingJourney(), [300, 301, 302], morning);
    journey = journey.startPlan(30, evening);
    expect(journey.pagesOn(evening), 3);
    expect(journey.portionPagesOn(evening), 0);

    journey = journey.recordPage(1, evening);
    expect(journey.portionPagesOn(evening), 1);
  });

  test('the next day starts a new portion from where the khatma is', () {
    var journey = const ReadingJourney().startPlan(30, morning);
    journey = readPages(journey, [1, 2, 3], morning);
    expect(journey.portionPagesOn(tomorrow), 0);
    journey = readPages(journey, [4, 5], tomorrow);
    expect(journey.portionPagesOn(tomorrow), 2);
  });

  test('explicitly correcting the plan updates the portion', () {
    var journey = const ReadingJourney().startPlan(30, morning);

    journey = journey.moveKhatmaTo(6, morning);
    expect(journey.plan!.advanced, 5);
    expect(journey.portionPagesOn(morning), 5);
  });

  test('regular browsing does not fill the portion', () {
    var journey = const ReadingJourney().startPlan(30, morning);
    for (final p in [100, 101, 102]) {
      journey = journey.recordPage(p, morning, khatma: false);
    }
    expect(journey.pagesOn(morning), 3);
    expect(journey.portionPagesOn(morning), 0);
  });

  test('the portion survives saving, and an older save starts afresh', () {
    var journey = const ReadingJourney().startPlan(30, morning);
    journey = readPages(journey, [1, 2], morning);
    final restored = ReadingJourney.fromJson(journey.toJson());
    expect(restored.portionPagesOn(evening), 2);

    final old = journey.toJson();
    (old['plan'] as Map).remove('day');
    expect(ReadingJourney.fromJson(old).portionPagesOn(evening), 0);
  });

  test(
    'missed days, weights and today’s stable goal survive serialization',
    () {
      final plan = const ReadingJourney().startPlan(30, morning);
      final later = morning.add(const Duration(days: 3));
      final kept = plan.configure(
        catchUp: false,
        weights: const [],
        alerts: false,
      );
      expect(kept.plan!.target(later), 21);
      final adjusted = plan.configure(
        catchUp: true,
        weights: [2, 0, 1, 1, 1],
        alerts: true,
      );
      final saved = ReadingJourney.fromJson(
        adjusted.recordPage(1, later).toJson(),
      ).plan!;
      expect(saved.target(later), 23);
      expect(saved.portions(later)[1], 0);
      expect(saved.portions(later).reduce((a, b) => a + b), 23);
      expect(saved.prayerAlerts, isTrue);
      expect(
        saved.portions(later).first,
        greaterThan(saved.portions(later).last),
      );
    },
  );

  test('gaps and repeated pages never finish a plan early; history survives a reset of the plan', () {
    var j = const ReadingJourney().startPlan(2, morning, startPage: 602);
    j = j
        .recordPage(604, morning, elapsed: 15)
        .recordPage(604, morning, elapsed: 15);
    expect(j.plan!.advanced, 1);
    expect(j.plan!.currentPage, 602);
    j = ReadingJourney.fromJson(j.toJson())
        .recordPage(602, morning, elapsed: 40);
    expect(j.plan!.currentPage, 603);
    j = j.recordPage(603, tomorrow, elapsed: 30);
    expect(j.plan, isNull);
    expect(j.completedKhatmas, 1);
    final log = ReadingJourney.fromJson(
      j.startPlan(30, tomorrow).cancelPlan().toJson(),
    ).history.single;
    expect(log['days'], 2);
    expect(log['seconds'], 85);
    expect(log['pages'], 3);
  });

  test('a new khatma spreads missed pages and shows them apart', () {
    var j = const ReadingJourney().startPlan(30, morning);
    expect(j.plan!.catchUp, isTrue);
    expect(j.plan!.missed(morning), 0);
    j = readPages(j, [for (var p = 1; p <= 6; p++) p], morning);
    // The rest of today's portion is not missed until the day ends.
    expect(j.plan!.missed(evening), 0);

    expect(j.plan!.missed(tomorrow), 15);
    expect(j.plan!.target(tomorrow), 21);
    expect(j.plan!.onTime(tomorrow), isTrue);
    // The day's own portion comes first; only what is beyond it catches up.
    j = readPages(j, [for (var p = 7; p <= 27; p++) p], tomorrow);
    expect(j.plan!.missed(tomorrow), 15);
    j = readPages(j, [for (var p = 28; p <= 32; p++) p], tomorrow);
    expect(j.plan!.missed(tomorrow), 10);
    expect(j.plan!.missed(tomorrow.add(const Duration(days: 1))), 10);
  });

  test('without catching up a late khatma no longer ends on time', () {
    final j = const ReadingJourney().startPlan(30, morning);
    final late = morning.add(const Duration(days: 10));
    // 604 pages over the 20 days left.
    expect(j.plan!.target(late), 31);
    expect(j.plan!.onTime(late), isTrue);
    final kept = j
        .configure(catchUp: false, weights: const [], alerts: false)
        .plan!;
    expect(kept.target(late), 21);
    expect(kept.onTime(late), isFalse);
    expect(kept.missed(late), 210);
  });
}
