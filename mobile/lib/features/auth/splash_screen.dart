import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.saffron,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🕉️', style: TextStyle(fontSize: 88))
                .animate()
                .scale(duration: 600.ms, curve: Curves.elasticOut)
                .then()
                .shimmer(duration: 1200.ms),
            const SizedBox(height: 16),
            Text('Sastra',
                style: AppText.h1.copyWith(color: Colors.white, fontSize: 40)),
            Text('Learn. Explore. Reflect.',
                style: AppText.body.copyWith(color: Colors.white70)),
            const SizedBox(height: 40),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 3),
            ),
          ],
        ),
      ),
    );
  }
}
