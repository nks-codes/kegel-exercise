import 'package:flutter_test/flutter_test.dart';
import 'package:kegelreminder/core/format.dart';
import 'package:kegelreminder/models/app_settings.dart';
import 'package:kegelreminder/models/session_record.dart';
import 'package:kegelreminder/models/stage.dart';
import 'package:kegelreminder/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StorageService', () {
    test('defaults when nothing is saved', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final storage = StorageService(await SharedPreferences.getInstance());
      final settings = storage.loadSettings();
      expect(settings.safetyAcknowledged, isFalse);
      expect(settings.soundEnabled, isTrue);
      expect(settings.vibrationEnabled, isTrue);
      expect(settings.selectedRoutineId, 'stage1');
      expect(storage.loadSessions(), isEmpty);
    });

    test('settings round trip', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final storage = StorageService(await SharedPreferences.getInstance());
      await storage.saveSettings(const AppSettings(
        safetyAcknowledged: true,
        soundEnabled: false,
        vibrationEnabled: false,
        selectedRoutineId: 'stage3',
      ));
      final loaded = storage.loadSettings();
      expect(loaded.safetyAcknowledged, isTrue);
      expect(loaded.soundEnabled, isFalse);
      expect(loaded.vibrationEnabled, isFalse);
      expect(loaded.selectedRoutineId, 'stage3');
    });

    test('sessions round trip including comfort', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final storage = StorageService(await SharedPreferences.getInstance());
      final record = SessionRecord(
        id: 'a',
        stageId: 'stage2',
        completedAt: DateTime(2026, 12, 2, 8, 30),
        repetitions: 8,
        durationSeconds: 69,
        squeezeSeconds: 3,
        relaxSeconds: 5,
        comfort: SessionComfort.uncomfortable,
      );
      await storage.saveSessions(<SessionRecord>[record]);
      final loaded = storage.loadSessions();
      expect(loaded.length, 1);
      expect(loaded.first.id, 'a');
      expect(loaded.first.completedAt, DateTime(2026, 12, 2, 8, 30));
      expect(loaded.first.comfort, SessionComfort.uncomfortable);
      expect(loaded.first.repetitions, 8);
    });

    test('corrupt data falls back safely', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        StorageService.settingsKey: 'not json',
        StorageService.sessionsKey: '{broken',
      });
      final storage = StorageService(await SharedPreferences.getInstance());
      expect(storage.loadSettings().safetyAcknowledged, isFalse);
      expect(storage.loadSessions(), isEmpty);
    });

    test('one bad record does not lose the others', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        StorageService.sessionsKey:
            '[{"id":"bad"},{"id":"ok","stageId":"stage1","completedAt":"2026-12-02T08:00:00.000",'
                '"repetitions":5,"durationSeconds":45,"squeezeSeconds":3,"relaxSeconds":5,"comfort":null}]',
      });
      final storage = StorageService(await SharedPreferences.getInstance());
      final loaded = storage.loadSessions();
      expect(loaded.length, 1);
      expect(loaded.first.id, 'ok');
      expect(loaded.first.comfort, isNull);
    });
  });

  group('Programme table', () {
    test('matches the approved progression', () {
      expect(programmeStages.length, 7);
      final expected = <List<int>>[
        // squeeze, relax, reps, sessions
        [3, 5, 5, 3],
        [3, 5, 8, 3],
        [5, 5, 8, 3],
        [5, 5, 10, 3],
        [7, 7, 10, 3],
        [10, 10, 10, 3],
        [10, 10, 10, 1],
      ];
      for (var i = 0; i < expected.length; i++) {
        final stage = programmeStages[i];
        expect(stage.squeezeSeconds, expected[i][0], reason: stage.name);
        expect(stage.relaxSeconds, expected[i][1], reason: stage.name);
        expect(stage.repetitions, expected[i][2], reason: stage.name);
        expect(stage.sessionsPerDay, expected[i][3], reason: stage.name);
      }
    });

    test('day ranges are contiguous and maintenance starts on day 43', () {
      expect(programmeStages.first.firstDay, 1);
      for (var i = 1; i < programmeStages.length - 1; i++) {
        expect(programmeStages[i].firstDay, programmeStages[i - 1].lastDay! + 1);
      }
      expect(programmeStages.last.id, 'maintenance');
      expect(programmeStages.last.firstDay, 43);
      expect(programmeStages.last.lastDay, isNull);
    });

    test('stageById falls back to Stage 1 for unknown ids', () {
      expect(stageById('stage4').repetitions, 10);
      expect(stageById('nope').id, 'stage1');
    });
  });

  group('formatDurationSeconds', () {
    test('formats seconds and minutes', () {
      expect(formatDurationSeconds(45), '45 sec');
      expect(formatDurationSeconds(60), '1 min');
      expect(formatDurationSeconds(125), '2 min 5 sec');
      expect(formatDurationSeconds(-3), '0 sec');
    });
  });
}
