import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import 'safety_info_screen.dart';

/// Minimal for Batch 1: exercise sound, vibration, safety information.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Exercise sounds', style: TextStyle(fontSize: 18)),
            subtitle: const Text('Beeps and tones during a session'),
            value: app.settings.soundEnabled,
            onChanged: (value) => app.setSoundEnabled(value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Vibration', style: TextStyle(fontSize: 18)),
            subtitle: const Text('If your phone supports it'),
            value: app.settings.vibrationEnabled,
            onChanged: (value) => app.setVibrationEnabled(value),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Safety information', style: TextStyle(fontSize: 18)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SafetyInfoScreen()),
            ),
          ),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'Privacy: everything is stored only on this phone. There is no account, '
            'no server and no data is sent anywhere.',
            style: TextStyle(fontSize: 15, height: 1.4, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          const Text(
            'Version 0.1.0 (Batch 1)',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
