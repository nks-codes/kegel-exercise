import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'session_screen.dart';

/// Opens the exercise session for the currently selected routine.
/// The user must press Start themselves; nothing calls this automatically.
void startSession(BuildContext context) {
  final stage = context.read<AppState>().selectedRoutine;
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => SessionScreen(stage: stage)),
  );
}
