import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/stage.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/big_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  void _openRoutinePicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final app = sheetContext.read<AppState>();
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 4),
                child: Text(
                  'Choose routine (Batch 1 testing)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              for (final routine in batch1Routines)
                ListTile(
                  title: Text(routine.name),
                  subtitle: Text(routine.summary),
                  trailing: routine.id == app.settings.selectedRoutineId
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () {
                    app.selectRoutine(routine.id);
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final stage = app.selectedRoutine;
    final progress = app.todayProgress();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  const Text(
                    'Kegel Reminder',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current routine',
                          style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          stage.name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stage.summary,
                          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => _openRoutinePicker(context),
                          child: const Text('Change routine (testing)'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Today's progress",
                          style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${progress.counted}/${progress.target} sessions',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (var i = 0; i < progress.target; i++)
                              Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Icon(
                                  i < progress.counted
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  size: 30,
                                  color: i < progress.counted
                                      ? AppColors.relax
                                      : AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next reminder',
                          style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Reminders will be added in a later update.',
                          style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            BigButton(
              label: 'Start Exercise',
              icon: Icons.play_arrow_rounded,
              onPressed: onStart,
            ),
          ],
        ),
      ),
    );
  }
}
