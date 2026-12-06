/// Formats a number of seconds for display, e.g. 125 -> "2 min 5 sec".
String formatDurationSeconds(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = safe ~/ 60;
  final seconds = safe % 60;
  if (minutes == 0) return '$seconds sec';
  if (seconds == 0) return '$minutes min';
  return '$minutes min $seconds sec';
}
