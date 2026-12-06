import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../logic/session_timeline.dart';

String phaseLabel(SessionPhase phase) {
  switch (phase) {
    case SessionPhase.getReady:
      return 'GET READY';
    case SessionPhase.squeeze:
      return 'SQUEEZE';
    case SessionPhase.relax:
      return 'RELAX';
    case SessionPhase.completed:
      return 'DONE';
  }
}

Color phaseColor(SessionPhase phase) {
  switch (phase) {
    case SessionPhase.getReady:
      return AppColors.getReady;
    case SessionPhase.squeeze:
      return AppColors.squeeze;
    case SessionPhase.relax:
      return AppColors.relax;
    case SessionPhase.completed:
      return AppColors.primary;
  }
}

/// Large circular timer: instruction, countdown, repetition, progress ring.
class CircularTimer extends StatelessWidget {
  const CircularTimer({super.key, required this.snapshot, this.paused = false});

  final SessionSnapshot snapshot;
  final bool paused;

  String get _repetitionText {
    if (snapshot.phase == SessionPhase.getReady) {
      return '${snapshot.totalRepetitions} repetitions';
    }
    return '${snapshot.repetition}/${snapshot.totalRepetitions}';
  }

  @override
  Widget build(BuildContext context) {
    final color = paused ? AppColors.getReady : phaseColor(snapshot.phase);
    final label = paused ? 'PAUSED' : phaseLabel(snapshot.phase);
    final semanticsLabel = '$label. ${snapshot.secondsRemaining} seconds. '
        'Repetition $_repetitionText';

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(math.min(constraints.maxWidth, constraints.maxHeight), 340.0);
        final ring = side * 0.06;
        return Semantics(
          label: semanticsLabel,
          child: ExcludeSemantics(
            child: SizedBox(
              width: side,
              height: side,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: snapshot.phaseProgress,
                  trackColor: AppColors.track,
                  progressColor: color,
                  strokeWidth: ring,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: side * 0.085,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: color,
                        ),
                      ),
                      if (snapshot.isCompleted)
                        Icon(Icons.check_rounded, size: side * 0.36, color: color)
                      else
                        Text(
                          '${snapshot.secondsRemaining}',
                          style: TextStyle(
                            fontSize: side * 0.36,
                            fontWeight: FontWeight.w700,
                            height: 1.05,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      Text(
                        _repetitionText,
                        style: TextStyle(
                          fontSize: side * 0.075,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..color = progressColor;
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) {
    return old.progress != progress ||
        old.progressColor != progressColor ||
        old.trackColor != trackColor ||
        old.strokeWidth != strokeWidth;
  }
}
