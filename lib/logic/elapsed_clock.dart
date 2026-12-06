/// Measures ACTIVE time only (time while paused is not counted).
abstract class ElapsedClock {
  void start();
  void stop();
  int get elapsedMs;
  bool get isRunning;
}

/// Real clock based on Dart's monotonic Stopwatch.
class StopwatchClock implements ElapsedClock {
  final Stopwatch _stopwatch = Stopwatch();

  @override
  void start() => _stopwatch.start();

  @override
  void stop() => _stopwatch.stop();

  @override
  int get elapsedMs => _stopwatch.elapsedMilliseconds;

  @override
  bool get isRunning => _stopwatch.isRunning;
}
