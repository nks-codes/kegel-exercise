import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/theme.dart';
import '../models/stage.dart';
import '../services/exercise_audio.dart';
import '../state/app_state.dart';
import '../state/session_controller.dart';
import '../widgets/big_button.dart';
import '../widgets/circular_timer.dart';
import 'completion_screen.dart';

/// The guided session. The user pressed Start once; everything after that
/// (get ready, squeeze, relax, repeats, finish) is automatic.
class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.stage});

  final ExerciseStage stage;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> with WidgetsBindingObserver {
  late final SessionController _controller;
  bool _autoPaused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final audio = context.read<ExerciseAudio>();
    final settings = context.read<AppState>().settings;
    _controller = SessionController(
      stage: widget.stage,
      onCue: (cue) => audio.playCue(
        cue,
        sound: settings.soundEnabled,
        vibration: settings.vibrationEnabled,
      ),
      onFinished: () {
        _finishSession();
      },
    );
    _setWakelock(true);
    _controller.start();
  }

  Future<void> _setWakelock(bool enabled) async {
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // Keeping the screen awake is a convenience; never block the session.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-pause whenever the app is not fully in the foreground.
    if (state != AppLifecycleState.resumed && _controller.runner.isRunning) {
      _controller.pause();
      setState(() => _autoPaused = true);
    }
  }

  Future<void> _finishSession() async {
    final appState = context.read<AppState>();
    final navigator = Navigator.of(context);
    final record = await appState.addCompletedSession(
      stage: widget.stage,
      completedAt: DateTime.now(),
      durationSeconds: _controller.timeline.totalSeconds,
    );
    if (!mounted) return;
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => CompletionScreen(recordId: record.id)),
    );
  }

  void _togglePause() {
    if (_controller.runner.isRunning) {
      _controller.pause();
    } else if (_controller.runner.isPaused) {
      _controller.resume();
    }
    setState(() => _autoPaused = false);
  }

  Future<void> _confirmEnd() async {
    if (_controller.runner.isFinished) return;
    final wasRunning = _controller.runner.isRunning;
    _controller.pause();
    final end = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End this session?'),
        content: const Text('An unfinished session is not counted as completed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('End session'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (end == true) {
      _controller.stop();
      Navigator.of(context).pop();
    } else if (wasRunning) {
      _controller.resume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _setWakelock(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmEnd();
      },
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final runner = _controller.runner;
              final snapshot = runner.snapshot;
              final paused = runner.isPaused;
              final finished = runner.isFinished;
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Column(
                  children: [
                    Text(
                      widget.stage.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.stage.summary,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
                    ),
                    Expanded(
                      child: Center(
                        child: CircularTimer(snapshot: snapshot, paused: paused),
                      ),
                    ),
                    SizedBox(
                      height: 28,
                      child: paused
                          ? Text(
                              _autoPaused
                                  ? 'Paused because the app left the screen.'
                                  : 'Paused. Press Resume when you are ready.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    BigButton(
                      label: paused ? 'Resume' : 'Pause',
                      icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                      onPressed: finished ? null : _togglePause,
                    ),
                    const SizedBox(height: 12),
                    BigOutlinedButton(
                      label: 'End session',
                      icon: Icons.stop_rounded,
                      onPressed: finished ? null : _confirmEnd,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
