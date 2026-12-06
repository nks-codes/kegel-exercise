import 'session_config.dart';

enum SessionPhase { getReady, squeeze, relax, completed }

/// One block of the session: get ready, or one squeeze, or one relax.
class SessionSegment {
  const SessionSegment({
    required this.phase,
    required this.repetition,
    required this.startMs,
    required this.durationMs,
  });

  final SessionPhase phase;

  /// 0 for get-ready, otherwise 1-based repetition number.
  final int repetition;
  final int startMs;
  final int durationMs;

  int get endMs => startMs + durationMs;
}

/// What the screen needs to draw at one moment in time.
class SessionSnapshot {
  const SessionSnapshot({
    required this.phase,
    required this.repetition,
    required this.totalRepetitions,
    required this.secondsRemaining,
    required this.phaseProgress,
    required this.segmentIndex,
  });

  final SessionPhase phase;
  final int repetition;
  final int totalRepetitions;
  final int secondsRemaining;

  /// 0.0 at the start of the current phase, 1.0 at its end.
  final double phaseProgress;
  final int segmentIndex;

  bool get isCompleted => phase == SessionPhase.completed;
}

/// Maps "active milliseconds elapsed" to a phase. Pure function of time,
/// so it is easy to test and cannot drift.
class SessionTimeline {
  SessionTimeline(this.config) : segments = _buildSegments(config);

  final SessionConfig config;
  final List<SessionSegment> segments;

  static List<SessionSegment> _buildSegments(SessionConfig c) {
    final list = <SessionSegment>[];
    var t = 0;
    final readyMs = c.getReadySeconds * 1000;
    list.add(SessionSegment(
      phase: SessionPhase.getReady,
      repetition: 0,
      startMs: t,
      durationMs: readyMs,
    ));
    t += readyMs;
    for (var rep = 1; rep <= c.repetitions; rep++) {
      final squeezeMs = c.squeezeSeconds * 1000;
      list.add(SessionSegment(
        phase: SessionPhase.squeeze,
        repetition: rep,
        startMs: t,
        durationMs: squeezeMs,
      ));
      t += squeezeMs;
      final relaxMs = c.relaxSeconds * 1000;
      list.add(SessionSegment(
        phase: SessionPhase.relax,
        repetition: rep,
        startMs: t,
        durationMs: relaxMs,
      ));
      t += relaxMs;
    }
    return List<SessionSegment>.unmodifiable(list);
  }

  int get totalMs => segments.last.endMs;
  int get totalSeconds => totalMs ~/ 1000;

  /// Index of the segment active at [elapsedMs]. Returns segments.length
  /// when the session is finished.
  int segmentIndexAt(int elapsedMs) {
    if (elapsedMs < 0) return 0;
    for (var i = 0; i < segments.length; i++) {
      if (elapsedMs < segments[i].endMs) return i;
    }
    return segments.length;
  }

  SessionSnapshot snapshotAt(int elapsedMs) {
    final clamped = elapsedMs < 0 ? 0 : elapsedMs;
    final index = segmentIndexAt(clamped);
    if (index >= segments.length) {
      return SessionSnapshot(
        phase: SessionPhase.completed,
        repetition: config.repetitions,
        totalRepetitions: config.repetitions,
        secondsRemaining: 0,
        phaseProgress: 1.0,
        segmentIndex: segments.length,
      );
    }
    final segment = segments[index];
    final into = clamped - segment.startMs;
    final remainingMs = segment.durationMs - into;
    return SessionSnapshot(
      phase: segment.phase,
      repetition: segment.repetition,
      totalRepetitions: config.repetitions,
      secondsRemaining: (remainingMs + 999) ~/ 1000,
      phaseProgress: into / segment.durationMs,
      segmentIndex: index,
    );
  }
}
