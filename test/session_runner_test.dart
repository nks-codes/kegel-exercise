import 'package:flutter_test/flutter_test.dart';
import 'package:kegelreminder/logic/elapsed_clock.dart';
import 'package:kegelreminder/logic/session_config.dart';
import 'package:kegelreminder/logic/session_runner.dart';
import 'package:kegelreminder/logic/session_timeline.dart';

/// A clock we control by hand. Only advances while "running".
class FakeClock implements ElapsedClock {
  int _elapsed = 0;
  bool _running = false;

  @override
  void start() => _running = true;

  @override
  void stop() => _running = false;

  @override
  int get elapsedMs => _elapsed;

  @override
  bool get isRunning => _running;

  void advance(int ms) {
    if (_running) _elapsed += ms;
  }
}

void main() {
  late FakeClock clock;
  late List<SessionCue> cues;
  late SessionRunner runner;

  setUp(() {
    clock = FakeClock();
    cues = <SessionCue>[];
    runner = SessionRunner(
      timeline: SessionTimeline(
        const SessionConfig(squeezeSeconds: 3, relaxSeconds: 5, repetitions: 2),
      ),
      clock: clock,
      onCue: cues.add,
    );
  });

  test('start fires the get-ready cue once', () {
    runner.start();
    runner.start();
    expect(cues, <SessionCue>[SessionCue.getReady]);
    expect(runner.isRunning, isTrue);
  });

  test('full session fires every cue once, in order', () {
    runner.start();
    clock.advance(5000);
    runner.tick();
    clock.advance(3000);
    runner.tick();
    clock.advance(5000);
    runner.tick();
    clock.advance(3000);
    runner.tick();
    clock.advance(5000);
    runner.tick();

    expect(cues, <SessionCue>[
      SessionCue.getReady,
      SessionCue.squeezeStart,
      SessionCue.relaxStart,
      SessionCue.finalSqueezeStart,
      SessionCue.relaxStart,
      SessionCue.completed,
    ]);
    expect(runner.isFinished, isTrue);
    expect(runner.snapshot.isCompleted, isTrue);
  });

  test('a very late tick still fires every missed cue once', () {
    runner.start();
    clock.advance(100000);
    runner.tick();
    runner.tick();
    expect(cues.length, 6);
    expect(cues.last, SessionCue.completed);
    expect(runner.isFinished, isTrue);
  });

  test('paused time is not counted', () {
    runner.start();
    clock.advance(2000);
    runner.tick();
    runner.pause();
    expect(runner.isPaused, isTrue);

    clock.advance(60000); // ignored: clock is stopped
    runner.tick();
    expect(clock.elapsedMs, 2000);
    expect(cues, <SessionCue>[SessionCue.getReady]);

    runner.resume();
    clock.advance(3000);
    runner.tick();
    expect(cues, <SessionCue>[SessionCue.getReady, SessionCue.squeezeStart]);
  });

  test('pause and resume do not repeat a cue', () {
    runner.start();
    runner.pause();
    runner.resume();
    runner.tick();
    expect(cues, <SessionCue>[SessionCue.getReady]);
  });

  test('stopped session never finishes or fires more cues', () {
    runner.start();
    clock.advance(1000);
    runner.tick();
    runner.stop();
    clock.advance(100000);
    runner.tick();
    expect(runner.isFinished, isFalse);
    expect(runner.isStopped, isTrue);
    expect(cues, <SessionCue>[SessionCue.getReady]);
  });

  test('pause before start does nothing', () {
    runner.pause();
    expect(runner.isPaused, isFalse);
    expect(runner.isStarted, isFalse);
  });

  test('single-repetition session uses the final cue', () {
    final localCues = <SessionCue>[];
    final localClock = FakeClock();
    final single = SessionRunner(
      timeline: SessionTimeline(
        const SessionConfig(squeezeSeconds: 2, relaxSeconds: 2, repetitions: 1),
      ),
      clock: localClock,
      onCue: localCues.add,
    );
    single.start();
    localClock.advance(5000);
    single.tick();
    expect(localCues, <SessionCue>[SessionCue.getReady, SessionCue.finalSqueezeStart]);
  });
}
