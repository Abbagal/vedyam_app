import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme.dart';
import '../../shared/widgets.dart';

/// Listen — passive, screen-light story immersion. Audio playback (just_audio)
/// can be wired to `media_url` later; this is the browsable, themed library.
class ListenScreen extends StatelessWidget {
  const ListenScreen({super.key});

  static const _stories = [
    ('🐒', 'Hanuman Leaps the Ocean', 'Courage', '6 min', AppColors.saffron),
    ('🪈', 'Krishna and the Butter', 'Joy', '4 min', AppColors.sky),
    ('🏹', 'Arjuna\'s Focus', 'Discipline', '5 min', AppColors.leaf),
    ('🦢', 'The Wise Swan', 'Wisdom', '3 min', AppColors.lotus),
    ('🌊', 'Churning the Ocean', 'Patience', '7 min', AppColors.marigold),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [const Text('🎧  '), Text('Listen', style: AppText.title)],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Featured(),
          const SizedBox(height: 20),
          Text('Story Collections', style: AppText.h2),
          const SizedBox(height: 12),
          ..._stories.asMap().entries.map((e) {
            final (emoji, title, theme, dur, color) = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _StoryTile(
                  emoji: emoji, title: title, theme: theme, dur: dur, color: color),
            ).animate().fadeIn(delay: (e.key * 70).ms).slideX(begin: 0.1);
          }),
        ],
      ),
    );
  }
}

class _Featured extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.lotus, AppColors.sky]),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today\'s Tale',
                    style: AppText.bodySoft.copyWith(color: Colors.white70)),
                const SizedBox(height: 4),
                Text('The Story of Prahlada',
                    style: AppText.h2.copyWith(color: Colors.white)),
                const SizedBox(height: 12),
                ChunkyButton(
                  label: 'Play',
                  icon: Icons.play_arrow_rounded,
                  expand: false,
                  color: Colors.white,
                  shadowColor: const Color(0xFFE0E0E0),
                  textColor: AppColors.lotus,
                  onPressed: () => _comingSoon(context),
                ),
              ],
            ),
          ),
          const Text('📿', style: TextStyle(fontSize: 56)),
        ],
      ),
    );
  }
}

class _StoryTile extends StatelessWidget {
  const _StoryTile(
      {required this.emoji,
      required this.title,
      required this.theme,
      required this.dur,
      required this.color});
  final String emoji, title, theme, dur;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      borderColor: color.withValues(alpha: 0.35),
      onTap: () => _comingSoon(context),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title),
                Text('$theme · $dur', style: AppText.bodySoft),
              ],
            ),
          ),
          Icon(Icons.play_circle_fill, color: color, size: 36),
        ],
      ),
    );
  }
}

void _comingSoon(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Audio narration coming soon 🎙️')),
  );
}
