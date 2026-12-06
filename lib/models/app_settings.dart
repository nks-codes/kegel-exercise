class AppSettings {
  const AppSettings({
    this.safetyAcknowledged = false,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.selectedRoutineId = 'stage1',
  });

  final bool safetyAcknowledged;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final String selectedRoutineId;

  AppSettings copyWith({
    bool? safetyAcknowledged,
    bool? soundEnabled,
    bool? vibrationEnabled,
    String? selectedRoutineId,
  }) {
    return AppSettings(
      safetyAcknowledged: safetyAcknowledged ?? this.safetyAcknowledged,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      selectedRoutineId: selectedRoutineId ?? this.selectedRoutineId,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'safetyAcknowledged': safetyAcknowledged,
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        'selectedRoutineId': selectedRoutineId,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    bool readBool(String key, bool fallback) {
      final value = json[key];
      return value is bool ? value : fallback;
    }

    final routine = json['selectedRoutineId'];
    return AppSettings(
      safetyAcknowledged: readBool('safetyAcknowledged', false),
      soundEnabled: readBool('soundEnabled', true),
      vibrationEnabled: readBool('vibrationEnabled', true),
      selectedRoutineId: routine is String ? routine : 'stage1',
    );
  }
}
