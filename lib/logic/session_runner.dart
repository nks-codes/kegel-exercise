import 'elapsed_clock.dart';
import 'session_timeline.dart';

/// Moments where a sound / vibration should happen.
enum SessionCue { getReady, squeezeStart, relaxStart, finalSqueezeStart, completed }

typedef CueCallback = void Function(SessionCue cue);

/// Drives a [SessionTimeline] from an [ElapsedClock] and fires cues exactly
/// once, in order, even if a tick is late. No Flutter imports.
class SessionRunner {
  SessionRunner({required this.timeline, required this.clock, this.onCue});

  final SessionTimeline timeline;
  final ElapsedClock clock;
  final CueCallback? onCue;

  bool _started = false;
  bool _paused = false;
  bool _finished = false;
  bool _stopped = false;
  int _lastIndex = -1;

  bool get isStarted => _started;
  bool get isPaused => _paused;
  bool get isFinished => _finished;
  bool get isStopped => _stopped;
  bool get isRunning => _started && !_paused && !_finished && !_stopped;

  SessionSnapshot get snapshot => timeline.snapshotAt(clock.elapsedMs);

  void start() {
    if (_started) return;
    _started = true;
    clock.start();
    _advance();
  }

  /// Call regularly (e.g. every 100 ms). Safe to call at any time.
  void tick() {
    if (!isRunning) return;
    _advance();
  }

  void pause() {
    if (!isRunning) return;
    _paused = true;
    clock.stop();
  }

  void resume() {
    if (!_started || !_paused || _finished || _stopped) return;
    _paused = false;
    clock.start();
  }

  /// Ends the session early. It will never be reported as finished.
  void stop() {
    if (_finished || _stopped) return;
    _stopped = true;
    clock.stop();
  }

  void _advance() {
    final index = timeline.segmentIndexAt(clock.elapsedMs);
    while (_lastIndex < index) {
      _lastIndex++;
      _emitCue(_lastIndex);
    }
    if (index >= timeline.segments.length) {
      _finished = true;
      clock.stop();
    }
  }

  void _emitCue(int index) {
    final callback = onCue;
    if (callback == null) return;
    if (index >= timeline.segments.length) {
      callback(SessionCue.completed);
      return;
    }
    final segment = timeline.segments[index];
    switch (segment.phase) {
      case SessionPhase.getReady:
        callback(SessionCue.getReady);
      case SessionPhase.squeeze:
        final isFinal = segment.repetition == timeline.config.repetitions;
        callback(isFinal ? SessionCue.finalSqueezeStart : SessionCue.squeezeStart);
      case SessionPhase.relax:
        callback(SessionCue.relaxStart);
      case SessionPhase.completed:
        break;
    }
  }
}
