import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'screens/safety_ack_screen.dart';
import 'screens/shell_screen.dart';
import 'state/app_state.dart';

class KegelApp extends StatelessWidget {
  const KegelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kegel Reminder',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _RootGate(),
    );
  }
}

/// Shows the safety acknowledgement until the user has accepted it.
class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final acknowledged =
        context.select<AppState, bool>((state) => state.settings.safetyAcknowledged);
    return acknowledged ? const ShellScreen() : const SafetyAckScreen();
  }
}
