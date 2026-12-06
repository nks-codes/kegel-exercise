import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/app_card.dart';

/// Safety text shown at first launch and again under Settings.
/// Full source references are added in Batch 4.
class SafetyContent extends StatelessWidget {
  const SafetyContent({super.key});

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3, right: 10),
            child: Icon(Icons.circle, size: 8, color: AppColors.primary),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, height: 1.4, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'This app is an exercise timer and reminder. It is not medical advice, '
          'diagnosis or treatment, and it does not promise any medical result.',
          style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('How to do it'),
              _bullet('Kegel exercises use the pelvic floor muscles.'),
              _bullet('You can find these muscles by noticing the ones you would use '
                  'to stop the flow of urine. Do this only to identify them. Never '
                  'practise by stopping urine while you pass urine.'),
              _bullet('Do the exercises with an empty bladder.'),
              _bullet('Keep your tummy, buttocks and thighs relaxed. Breathe normally.'),
              _bullet('Squeeze gently and deliberately, never as hard as possible.'),
              _bullet('Relax the muscles completely between repetitions.'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('Important warnings'),
              _bullet('Never force a contraction and never continue through pain.'),
              _bullet('More repetitions do not necessarily mean better results.'),
              _bullet('Speak to a qualified healthcare professional before starting if '
                  'you have pelvic pain, tight pelvic floor muscles, painful urination '
                  'or unexplained pelvic symptoms.'),
              _bullet("If you are recovering from pelvic surgery or childbirth, follow "
                  "your healthcare professional's instructions."),
              _bullet('Stop and seek medical advice if you have pain, discomfort, '
                  'worsening urinary symptoms or other concerning symptoms.'),
              _bullet('The default programme is not right for everyone. You can stay at '
                  'a stage, repeat it, or go back to an easier one.'),
            ],
          ),
        ),
      ],
    );
  }
}
