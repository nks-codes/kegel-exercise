import '../models/session_record.dart';

bool isSameLocalDay(DateTime a, DateTime b) {
  final la = a.toLocal();
  final lb = b.toLocal();
  return la.year == lb.year && la.month == lb.month && la.day == lb.day;
}

class DailyProgress {
  const DailyProgress({required this.completedToday, required this.target});

  /// Every completed session today, including extras beyond the target.
  final int completedToday;
  final int target;

  /// Sessions that count towards the target (never more than the target).
  int get counted => completedToday > target ? target : completedToday;

  int get remaining => completedToday >= target ? 0 : target - completedToday;

  bool get targetReached => completedToday >= target;
}

DailyProgress dailyProgressFor(
  List<SessionRecord> records,
  DateTime now,
  int target,
) {
  var count = 0;
  for (final record in records) {
    if (isSameLocalDay(record.completedAt, now)) count++;
  }
  return DailyProgress(completedToday: count, target: target);
}
