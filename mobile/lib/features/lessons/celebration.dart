import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme.dart';
import '../../shared/widgets.dart';

/// A celebratory overlay shown after completing a lesson or passing a quiz.
Future<void> showCelebration(
  BuildContext context, {
  required int xp,
  int streak = 0,
  String title = 'Well done! 🎉',
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => _CelebrationDialog(xp: xp, streak: streak, title: title),
  );
}

class _CelebrationDialog extends StatefulWidget {
  const _CelebrationDialog(
      {required this.xp, required this.streak, required this.title});
  final int xp;
  final int streak;
  final String title;

  @override
  State<_CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<_CelebrationDialog> {
  late final ConfettiController _confetti =
      ConfettiController(duration: const Duration(seconds: 2));

  @override
  void initState() {
    super.initState();
    _confetti.play();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg)),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 72))
                    .animate()
                    .scale(curve: Curves.elasticOut, duration: 700.ms),
                const SizedBox(height: 12),
                Text(widget.title, style: AppText.h2),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StatChip(
                        icon: Icons.bolt,
                        value: '+${widget.xp} XP',
                        color: AppColors.xp),
                    if (widget.streak > 0) ...[
                      const SizedBox(width: 10),
                      StatChip(
                          icon: Icons.local_fire_department,
                          value: '${widget.streak}',
                          color: AppColors.streak),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                ChunkyButton(
                  label: 'Continue',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
        ConfettiWidget(
          confettiController: _confetti,
          blastDirection: pi / 2,
          maxBlastForce: 20,
          minBlastForce: 8,
          emissionFrequency: 0.05,
          numberOfParticles: 25,
          gravity: 0.2,
          colors: const [
            AppColors.saffron,
            AppColors.leaf,
            AppColors.sky,
            AppColors.marigold,
            AppColors.lotus,
          ],
        ),
      ],
    );
  }
}
