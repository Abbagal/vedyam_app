import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../shared/widgets.dart';
import 'celebration.dart';

final _lessonDetailProvider =
    FutureProvider.family<LessonModel, int>((ref, id) {
  return ref.watch(repositoryProvider).lesson(id);
});

class LessonPlayerScreen extends ConsumerStatefulWidget {
  const LessonPlayerScreen({super.key, required this.lessonId});
  final int lessonId;
  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends ConsumerState<LessonPlayerScreen> {
  int _step = 0;
  int? _selectedChoice;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final lesson = ref.watch(_lessonDetailProvider(widget.lessonId));
    return Scaffold(
      body: SafeArea(
        child: lesson.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorRetry(
            message: 'Could not load this lesson.',
            onRetry: () => ref.invalidate(_lessonDetailProvider(widget.lessonId)),
          ),
          data: (l) => _buildPlayer(l),
        ),
      ),
    );
  }

  Widget _buildPlayer(LessonModel l) {
    final blocks = l.blocks;
    if (blocks.isEmpty) {
      return const Center(child: Text('No content.'));
    }
    final block = blocks[_step];
    final progress = (_step + 1) / blocks.length;
    final isInteraction = block.type == 'interaction';
    final canContinue = !isInteraction || _selectedChoice != null;

    return Column(
      children: [
        // Top bar: close + progress
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.inkSoft),
                onPressed: () => context.pop(),
              ),
              Expanded(
                child: LinearPercentIndicator(
                  lineHeight: 14,
                  percent: progress.clamp(0, 1),
                  backgroundColor: AppColors.hairline,
                  progressColor: AppColors.leaf,
                  barRadius: const Radius.circular(8),
                  animation: true,
                  animateFromLastPercent: true,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              key: ValueKey(_step),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BlockHeader(type: block.type),
                const SizedBox(height: 16),
                if (block.title.isNotEmpty)
                  Text(block.title, style: AppText.h2),
                const SizedBox(height: 10),
                Text(block.body, style: AppText.body.copyWith(height: 1.5)),
                if (isInteraction) ...[
                  const SizedBox(height: 20),
                  ..._buildChoices(block),
                ],
              ],
            ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.08),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: _submitting
              ? const LoadingView()
              : ChunkyButton(
                  label: _step == blocks.length - 1 ? 'Finish' : 'Continue',
                  enabled: canContinue,
                  onPressed: canContinue ? () => _next(l) : null,
                ),
        ),
      ],
    );
  }

  List<Widget> _buildChoices(BlockModel block) {
    final choices = (block.data?['choices'] as List?) ?? [];
    final correct = block.data?['correct'] as int?;
    return List.generate(choices.length, (i) {
      final selected = _selectedChoice == i;
      final showResult = _selectedChoice != null;
      Color border = AppColors.hairline;
      if (showResult && i == correct) border = AppColors.leaf;
      if (showResult && selected && i != correct) border = AppColors.coral;

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: showResult ? null : () => setState(() => _selectedChoice = i),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: border, width: 2.5),
            ),
            child: Row(
              children: [
                Expanded(child: Text('${choices[i]}', style: AppText.body)),
                if (showResult && i == correct)
                  const Icon(Icons.check_circle, color: AppColors.leaf),
                if (showResult && selected && i != correct)
                  const Icon(Icons.cancel, color: AppColors.coral),
              ],
            ),
          ),
        ),
      );
    });
  }

  Future<void> _next(LessonModel l) async {
    if (_step < l.blocks.length - 1) {
      setState(() {
        _step++;
        _selectedChoice = null;
      });
      return;
    }
    // Finished — complete lesson, award XP, celebrate.
    setState(() => _submitting = true);
    try {
      final res =
          await ref.read(repositoryProvider).completeLesson(widget.lessonId);
      await ref.read(authProvider.notifier).refreshUser();
      ref.invalidate(lessonsProvider(l.courseId));
      if (!mounted) return;
      await showCelebration(
        context,
        xp: res['xp_earned'] ?? l.xpReward,
        streak: res['streak_count'] ?? 0,
      );
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _BlockHeader extends StatelessWidget {
  const _BlockHeader({required this.type});
  final String type;

  @override
  Widget build(BuildContext context) {
    final map = {
      'story': ('📖', 'Story', AppColors.lotus),
      'explanation': ('💡', 'Learn', AppColors.sky),
      'visual': ('🎨', 'See', AppColors.marigold),
      'interaction': ('🤔', 'Your turn', AppColors.saffron),
    };
    final (emoji, label, color) = map[type] ?? ('📖', 'Lesson', AppColors.saffron);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 6),
          Text(label,
              style: AppText.title.copyWith(color: color, fontSize: 15)),
        ],
      ),
    );
  }
}
