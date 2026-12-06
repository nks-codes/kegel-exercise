/// One exercise routine (a programme stage, maintenance, or a test routine).
class ExerciseStage {
  const ExerciseStage({
    required this.id,
    required this.name,
    required this.squeezeSeconds,
    required this.relaxSeconds,
    required this.repetitions,
    required this.sessionsPerDay,
    this.firstDay,
    this.lastDay,
    this.isTestRoutine = false,
  });

  final String id;
  final String name;
  final int squeezeSeconds;
  final int relaxSeconds;
  final int repetitions;
  final int sessionsPerDay;
  final int? firstDay;
  final int? lastDay;
  final bool isTestRoutine;

  String get summary =>
      '$squeezeSeconds sec squeeze · $relaxSeconds sec relax · $repetitions repetitions';
}

/// The approved default programme (6 stages + maintenance).
/// Stage 0 and the optional 2-second start arrive in Batch 2.
const List<ExerciseStage> programmeStages = [
  ExerciseStage(
    id: 'stage1',
    name: 'Stage 1',
    squeezeSeconds: 3,
    relaxSeconds: 5,
    repetitions: 5,
    sessionsPerDay: 3,
    firstDay: 1,
    lastDay: 7,
  ),
  ExerciseStage(
    id: 'stage2',
    name: 'Stage 2',
    squeezeSeconds: 3,
    relaxSeconds: 5,
    repetitions: 8,
    sessionsPerDay: 3,
    firstDay: 8,
    lastDay: 14,
  ),
  ExerciseStage(
    id: 'stage3',
    name: 'Stage 3',
    squeezeSeconds: 5,
    relaxSeconds: 5,
    repetitions: 8,
    sessionsPerDay: 3,
    firstDay: 15,
    lastDay: 21,
  ),
  ExerciseStage(
    id: 'stage4',
    name: 'Stage 4',
    squeezeSeconds: 5,
    relaxSeconds: 5,
    repetitions: 10,
    sessionsPerDay: 3,
    firstDay: 22,
    lastDay: 28,
  ),
  ExerciseStage(
    id: 'stage5',
    name: 'Stage 5',
    squeezeSeconds: 7,
    relaxSeconds: 7,
    repetitions: 10,
    sessionsPerDay: 3,
    firstDay: 29,
    lastDay: 35,
  ),
  ExerciseStage(
    id: 'stage6',
    name: 'Stage 6',
    squeezeSeconds: 10,
    relaxSeconds: 10,
    repetitions: 10,
    sessionsPerDay: 3,
    firstDay: 36,
    lastDay: 42,
  ),
  ExerciseStage(
    id: 'maintenance',
    name: 'Maintenance',
    squeezeSeconds: 10,
    relaxSeconds: 10,
    repetitions: 10,
    sessionsPerDay: 1,
    firstDay: 43,
  ),
];

/// A very short routine so the timer can be tested end to end quickly.
/// Only offered in Batch 1 for testing; it is not part of the programme.
const ExerciseStage quickTestRoutine = ExerciseStage(
  id: 'test',
  name: 'Quick test',
  squeezeSeconds: 2,
  relaxSeconds: 2,
  repetitions: 2,
  sessionsPerDay: 3,
  isTestRoutine: true,
);

final List<ExerciseStage> batch1Routines = [...programmeStages, quickTestRoutine];

ExerciseStage stageById(String id) {
  for (final stage in batch1Routines) {
    if (stage.id == id) return stage;
  }
  return programmeStages.first;
}
