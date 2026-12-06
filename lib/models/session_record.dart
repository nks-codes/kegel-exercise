enum SessionComfort { comfortable, uncomfortable }

/// A COMPLETED session. Abandoned sessions are never saved.
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.stageId,
    required this.completedAt,
    required this.repetitions,
    required this.durationSeconds,
    required this.squeezeSeconds,
    required this.relaxSeconds,
    this.comfort,
  });

  final String id;
  final String stageId;
  final DateTime completedAt;
  final int repetitions;
  final int durationSeconds;
  final int squeezeSeconds;
  final int relaxSeconds;
  final SessionComfort? comfort;

  SessionRecord withComfort(SessionComfort value) {
    return SessionRecord(
      id: id,
      stageId: stageId,
      completedAt: completedAt,
      repetitions: repetitions,
      durationSeconds: durationSeconds,
      squeezeSeconds: squeezeSeconds,
      relaxSeconds: relaxSeconds,
      comfort: value,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'stageId': stageId,
        'completedAt': completedAt.toIso8601String(),
        'repetitions': repetitions,
        'durationSeconds': durationSeconds,
        'squeezeSeconds': squeezeSeconds,
        'relaxSeconds': relaxSeconds,
        'comfort': comfort?.name,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> json) {
    SessionComfort? comfort;
    final rawComfort = json['comfort'];
    for (final value in SessionComfort.values) {
      if (value.name == rawComfort) comfort = value;
    }
    return SessionRecord(
      id: json['id'] as String,
      stageId: json['stageId'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
      repetitions: json['repetitions'] as int,
      durationSeconds: json['durationSeconds'] as int,
      squeezeSeconds: json['squeezeSeconds'] as int,
      relaxSeconds: json['relaxSeconds'] as int,
      comfort: comfort,
    );
  }
}
