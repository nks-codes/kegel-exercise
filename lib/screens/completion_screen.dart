import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/session_record.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/big_button.dart';

class CompletionScreen extends StatelessWidget {
  const CompletionScreen({super.key, required this.recordId});

  final String recordId;

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    SessionRecord? record;
    for (final item in app.sessions) {
      if (item.id == recordId) record = item;
    }
    final progress = app.todayProgress();
    final comfort = record?.comfort;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: 8),
                    const Icon(Icons.check_circle_rounded, size: 84, color: AppColors.relax),
                    const SizedBox(height: 12),
                    const Text(
                      'Great Job!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You have completed your Kegel session.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    AppCard(
                      child: Column(
                        children: [
                          _row('Repetitions', '${record?.repetitions ?? '-'}'),
                          _row(
                            'Session time',
                            record == null ? '-' : formatDurationSeconds(record.durationSeconds),
                          ),
                          _row(
                            "Today's sessions",
                            '${progress.counted}/${progress.target}',
                          ),
                          _row('Remaining today', '${progress.remaining}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'How did that feel?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ComfortButton(
                            label: 'Comfortable',
                            selected: comfort == SessionComfort.comfortable,
                            onPressed: record == null
                                ? null
                                : () => context
                                    .read<AppState>()
                                    .setComfort(recordId, SessionComfort.comfortable),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ComfortButton(
                            label: 'Uncomfortable or tiring',
                            selected: comfort == SessionComfort.uncomfortable,
                            onPressed: record == null
                                ? null
                                : () => context
                                    .read<AppState>()
                                    .setComfort(recordId, SessionComfort.uncomfortable),
                          ),
                        ),
                      ],
                    ),
                    if (comfort == SessionComfort.uncomfortable) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Thank you for letting us know. Rest and do not push through '
                        'pain. If discomfort continues, speak to a qualified '
                        'healthcare professional.',
                        style: TextStyle(fontSize: 15, height: 1.4, color: AppColors.textPrimary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              BigButton(
                label: 'Done',
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComfortButton extends StatelessWidget {
  const _ComfortButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(60),
        backgroundColor: selected ? AppColors.cardBackground : null,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.track,
          width: selected ? 2.5 : 1.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }
}
