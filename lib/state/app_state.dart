import 'package:flutter/foundation.dart';

import '../logic/daily_progress.dart';
import '../models/app_settings.dart';
import '../models/session_record.dart';
import '../models/stage.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  AppSettings settings = const AppSettings();
  List<SessionRecord> sessions = <SessionRecord>[];

  void load() {
    settings = _storage.loadSettings();
    sessions = _storage.loadSessions();
    notifyListeners();
  }

  ExerciseStage get selectedRoutine => stageById(settings.selectedRoutineId);

  DailyProgress todayProgress([DateTime? now]) {
    return dailyProgressFor(
      sessions,
      now ?? DateTime.now(),
      selectedRoutine.sessionsPerDay,
    );
  }

  Future<void> _updateSettings(AppSettings next) async {
    settings = next;
    notifyListeners();
    await _storage.saveSettings(next);
  }

  Future<void> acknowledgeSafety() =>
      _updateSettings(settings.copyWith(safetyAcknowledged: true));

  Future<void> setSoundEnabled(bool value) =>
      _updateSettings(settings.copyWith(soundEnabled: value));

  Future<void> setVibrationEnabled(bool value) =>
      _updateSettings(settings.copyWith(vibrationEnabled: value));

  Future<void> selectRoutine(String id) =>
      _updateSettings(settings.copyWith(selectedRoutineId: id));

  /// Only call this for a session that really finished all repetitions.
  Future<SessionRecord> addCompletedSession({
    required ExerciseStage stage,
    required DateTime completedAt,
    required int durationSeconds,
  }) async {
    final record = SessionRecord(
      id: completedAt.microsecondsSinceEpoch.toString(),
      stageId: stage.id,
      completedAt: completedAt,
      repetitions: stage.repetitions,
      durationSeconds: durationSeconds,
      squeezeSeconds: stage.squeezeSeconds,
      relaxSeconds: stage.relaxSeconds,
    );
    sessions = <SessionRecord>[...sessions, record];
    notifyListeners();
    await _storage.saveSessions(sessions);
    return record;
  }

  Future<void> setComfort(String recordId, SessionComfort comfort) async {
    sessions = sessions
        .map((s) => s.id == recordId ? s.withComfort(comfort) : s)
        .toList();
    notifyListeners();
    await _storage.saveSessions(sessions);
  }
}
