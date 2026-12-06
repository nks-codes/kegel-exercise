import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/session_record.dart';

/// Local-only storage. Nothing ever leaves the device.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String settingsKey = 'settings_v1';
  static const String sessionsKey = 'sessions_v1';

  AppSettings loadSettings() {
    final raw = _prefs.getString(settingsKey);
    if (raw == null) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
    } catch (_) {
      // Corrupt data: fall back to defaults.
    }
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  List<SessionRecord> loadSessions() {
    final raw = _prefs.getString(sessionsKey);
    if (raw == null) return <SessionRecord>[];
    final result = <SessionRecord>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            try {
              result.add(SessionRecord.fromJson(item));
            } catch (_) {
              // Skip one bad record, keep the rest.
            }
          }
        }
      }
    } catch (_) {
      // Corrupt list: return whatever was parsed.
    }
    return result;
  }

  Future<void> saveSessions(List<SessionRecord> sessions) async {
    final encoded = jsonEncode(sessions.map((s) => s.toJson()).toList());
    await _prefs.setString(sessionsKey, encoded);
  }
}
