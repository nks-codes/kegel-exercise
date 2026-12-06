import 'dart:async';

import 'package:flutter/foundation.dart';

import '../logic/elapsed_clock.dart';
import '../logic/session_config.dart';
import '../logic/session_runner.dart';
import '../logic/session_timeline.dart';
import '../models/stage.dart';

/// Thin Flutter wrapper around [SessionRunner]: ticks it 10x per second and
/// tells the UI to redraw. All timing decisions live in the runner.
class SessionController extends ChangeNotifier {
  SessionController({
    required ExerciseStage stage,
    required CueCallback onCue,
    required VoidCallback onFinished,
    ElapsedClock? clock,
  })  : timeline = SessionTimeline(SessionConfig.fromStage(stage)),
        _onFinished = onFinished {
    runner = SessionRunner(
      timeline: timeline,
      clock: clock ?? StopwatchClock(),
      onCue: onCue,
    );
  }

  final SessionTimeline timeline;
  late final SessionRunner runner;
  final VoidCallback _onFinished;

  Timer? _timer;
  bool _finishedNotified = false;

  void start() {
    runner.start();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _onTick());
    notifyListeners();
  }

  void pause() {
    runner.pause();
    notifyListeners();
  }

  void resume() {
    runner.resume();
    notifyListeners();
  }

  void stop() {
    runner.stop();
    _timer?.cancel();
    notifyListeners();
  }

  void _onTick() {
    if (!runner.isRunning && !runner.isFinished) return;
    runner.tick();
    notifyListeners();
    if (runner.isFinished && !_finishedNotified) {
      _finishedNotified = true;
      _timer?.cancel();
      _onFinished();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    runner.stop();
    super.dispose();
  }
}
