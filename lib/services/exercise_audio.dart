import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../logic/session_runner.dart';

/// Exercise cue sounds and haptics ONLY. Reminder alarms (Batch 3) are a
/// completely separate system and must never share code with this class.
/// Every call is wrapped so an audio problem can never break the timer.
class ExerciseAudio {
  static const Map<SessionCue, String> _assets = <SessionCue, String>{
    SessionCue.getReady: 'sounds/prepare.wav',
    SessionCue.squeezeStart: 'sounds/squeeze.wav',
    SessionCue.relaxStart: 'sounds/relax.wav',
    SessionCue.finalSqueezeStart: 'sounds/final.wav',
    SessionCue.completed: 'sounds/success.wav',
  };

  final Map<SessionCue, AudioPlayer> _players = <SessionCue, AudioPlayer>{};
  bool _ready = false;

  /// Preloads the short sounds. Safe to call without awaiting.
  Future<void> init() async {
    try {
      await AudioCache.instance.loadAll(_assets.values.toList());
      for (final cue in _assets.keys) {
        final player = AudioPlayer();
        await player.setPlayerMode(PlayerMode.lowLatency);
        _players[cue] = player;
      }
      _ready = true;
    } catch (e) {
      debugPrint('ExerciseAudio init failed: $e');
    }
  }

  void playCue(SessionCue cue, {required bool sound, required bool vibration}) {
    if (vibration) _vibrate(cue);
    if (sound) _play(cue);
  }

  Future<void> _play(SessionCue cue) async {
    final player = _players[cue];
    final asset = _assets[cue];
    if (!_ready || player == null || asset == null) return;
    try {
      await player.play(AssetSource(asset));
    } catch (e) {
      debugPrint('ExerciseAudio play failed: $e');
    }
  }

  void _vibrate(SessionCue cue) {
    try {
      switch (cue) {
        case SessionCue.getReady:
          HapticFeedback.selectionClick();
        case SessionCue.squeezeStart:
          HapticFeedback.vibrate();
        case SessionCue.relaxStart:
          HapticFeedback.lightImpact();
        case SessionCue.finalSqueezeStart:
          HapticFeedback.vibrate();
        case SessionCue.completed:
          HapticFeedback.mediumImpact();
      }
    } catch (e) {
      debugPrint('ExerciseAudio haptic failed: $e');
    }
  }

  Future<void> dispose() async {
    for (final player in _players.values) {
      try {
        await player.dispose();
      } catch (_) {}
    }
    _players.clear();
    _ready = false;
  }
}
