import 'package:flutter/material.dart';

import 'safety_content.dart';

/// Read-only copy of the safety information (opened from Settings).
class SafetyInfoScreen extends StatelessWidget {
  const SafetyInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety information'),
        backgroundColor: Colors.white,
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: SafetyContent(),
        ),
      ),
    );
  }
}
