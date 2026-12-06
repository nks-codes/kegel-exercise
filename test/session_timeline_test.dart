import 'package:flutter_test/flutter_test.dart';
import 'package:kegelreminder/logic/session_config.dart';
import 'package:kegelreminder/logic/session_timeline.dart';

void main() {
  // 3 sec squeeze, 5 sec relax, 2 reps, 5 sec get ready.
  const config = SessionConfig(squeezeSeconds: 3, relaxSeconds: 5, repetitions: 2);
  final timeline = SessionTimeline(config);

  test('builds get-ready plus squeeze/relax pairs', () {
    expect(timeline.segments.length, 5);
    expect(timeline.totalMs, 21000);
    expect(timeline.totalSeconds, 21);
    expect(timeline.segments[0].phase, SessionPhase.getReady);
    expect(timeline.segments[1].phase, SessionPhase.squeeze);
    expect(timeline.segments[2].phase, SessionPhase.relax);
    expect(timeline.segments[3].phase, SessionPhase.squeeze);
    expect(timeline.segments[4].phase, SessionPhase.relax);
  });

  test('segment boundaries are exact', () {
    expect(timeline.segmentIndexAt(0), 0);
    expect(timeline.segmentIndexAt(4999), 0);
    expect(timeline.segmentIndexAt(5000), 1);
    expect(timeline.segmentIndexAt(7999), 1);
    expect(timeline.segmentIndexAt(8000), 2);
    expect(timeline.segmentIndexAt(12999), 2);
    expect(timeline.segmentIndexAt(13000), 3);
    expect(timeline.segmentIndexAt(15999), 3);
    expect(timeline.segmentIndexAt(16000), 4);
    expect(timeline.segmentIndexAt(20999), 4);
    expect(timeline.segmentIndexAt(21000), 5);
    expect(timeline.segmentIndexAt(999999), 5);
  });

  test('negative time is treated as the start', () {
    expect(timeline.segmentIndexAt(-50), 0);
    expect(timeline.snapshotAt(-50).secondsRemaining, 5);
  });

  test('countdown number rounds up and never shows 0 mid-phase', () {
    expect(timeline.snapshotAt(0).secondsRemaining, 5);
    expect(timeline.snapshotAt(1).secondsRemaining, 5);
    expect(timeline.snapshotAt(1000).secondsRemaining, 4);
    expect(timeline.snapshotAt(4999).secondsRemaining, 1);
    expect(timeline.snapshotAt(5000).secondsRemaining, 3);
    expect(timeline.snapshotAt(6001).secondsRemaining, 2);
    expect(timeline.snapshotAt(7999).secondsRemaining, 1);
    expect(timeline.snapshotAt(8000).secondsRemaining, 5);
  });

  test('snapshot reports phase and repetition', () {
    final getReady = timeline.snapshotAt(100);
    expect(getReady.phase, SessionPhase.getReady);
    expect(getReady.repetition, 0);

    final squeeze1 = timeline.snapshotAt(5100);
    expect(squeeze1.phase, SessionPhase.squeeze);
    expect(squeeze1.repetition, 1);
    expect(squeeze1.totalRepetitions, 2);

    final relax2 = timeline.snapshotAt(16100);
    expect(relax2.phase, SessionPhase.relax);
    expect(relax2.repetition, 2);
  });

  test('phase progress goes from 0 to 1 inside a phase', () {
    expect(timeline.snapshotAt(5000).phaseProgress, 0.0);
    expect(timeline.snapshotAt(6500).phaseProgress, closeTo(0.5, 0.0001));
    expect(timeline.snapshotAt(7999).phaseProgress, closeTo(0.9997, 0.001));
  });

  test('finished session reports completed', () {
    final done = timeline.snapshotAt(21000);
    expect(done.isCompleted, isTrue);
    expect(done.secondsRemaining, 0);
    expect(done.repetition, 2);
    expect(done.phaseProgress, 1.0);
  });

  test('a full Stage 1 session has the expected length', () {
    const stage1 = SessionConfig(squeezeSeconds: 3, relaxSeconds: 5, repetitions: 5);
    // 5 get ready + 5 x (3 + 5) = 45 seconds
    expect(SessionTimeline(stage1).totalSeconds, 45);
  });
}
