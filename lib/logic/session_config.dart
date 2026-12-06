import '../models/stage.dart';

/// Pure timing settings for one session. No Flutter imports.
class SessionConfig {
  const SessionConfig({
    required this.squeezeSeconds,
    required this.relaxSeconds,
    required this.repetitions,
    this.getReadySeconds = 5,
  })  : assert(squeezeSeconds > 0),
        assert(relaxSeconds > 0),
        assert(repetitions > 0),
        assert(getReadySeconds > 0);

  factory SessionConfig.fromStage(ExerciseStage stage, {int getReadySeconds = 5}) {
    return SessionConfig(
      squeezeSeconds: stage.squeezeSeconds,
      relaxSeconds: stage.relaxSeconds,
      repetitions: stage.repetitions,
      getReadySeconds: getReadySeconds,
    );
  }

  final int squeezeSeconds;
  final int relaxSeconds;
  final int repetitions;
  final int getReadySeconds;
}
