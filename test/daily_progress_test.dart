import 'package:flutter_test/flutter_test.dart';
import 'package:kegelreminder/logic/daily_progress.dart';
import 'package:kegelreminder/models/session_record.dart';

SessionRecord recordAt(DateTime time, {String id = 'x'}) {
  return SessionRecord(
    id: '$id${time.microsecondsSinceEpoch}',
    stageId: 'stage1',
    completedAt: time,
    repetitions: 5,
    durationSeconds: 45,
    squeezeSeconds: 3,
    relaxSeconds: 5,
  );
}

void main() {
  final now = DateTime(2026, 12, 2, 12, 0);

  test('no sessions means nothing completed', () {
    final progress = dailyProgressFor(<SessionRecord>[], now, 3);
    expect(progress.completedToday, 0);
    expect(progress.counted, 0);
    expect(progress.remaining, 3);
    expect(progress.targetReached, isFalse);
  });

  test('counts only sessions from the same local day', () {
    final records = <SessionRecord>[
      recordAt(DateTime(2026, 12, 2, 0, 0, 1)),
      recordAt(DateTime(2026, 12, 2, 23, 59, 59)),
      recordAt(DateTime(2026, 12, 1, 23, 59, 59)),
      recordAt(DateTime(2026, 12, 3, 0, 0, 0)),
    ];
    final progress = dailyProgressFor(records, now, 3);
    expect(progress.completedToday, 2);
    expect(progress.remaining, 1);
  });

  test('extra sessions are saved but not counted beyond the target', () {
    final records = <SessionRecord>[
      recordAt(DateTime(2026, 12, 2, 8, 0)),
      recordAt(DateTime(2026, 12, 2, 9, 0)),
      recordAt(DateTime(2026, 12, 2, 10, 0)),
      recordAt(DateTime(2026, 12, 2, 11, 0)),
    ];
    final progress = dailyProgressFor(records, now, 3);
    expect(progress.completedToday, 4);
    expect(progress.counted, 3);
    expect(progress.remaining, 0);
    expect(progress.targetReached, isTrue);
  });

  test('a target of 1 (maintenance default) is reached by one session', () {
    final records = <SessionRecord>[recordAt(DateTime(2026, 12, 2, 8, 0))];
    final progress = dailyProgressFor(records, now, 1);
    expect(progress.counted, 1);
    expect(progress.remaining, 0);
  });

  test('isSameLocalDay compares calendar days', () {
    expect(isSameLocalDay(DateTime(2026, 1, 1, 0, 0), DateTime(2026, 1, 1, 23, 59)), isTrue);
    expect(isSameLocalDay(DateTime(2026, 1, 1, 23, 59), DateTime(2026, 1, 2, 0, 0)), isFalse);
  });
}
