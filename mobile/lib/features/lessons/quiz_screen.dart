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

final _quizProvider = FutureProvider.family<List<QuestionModel>, ({int c, int b})>(
  (ref, k) => ref.watch(repositoryProvider).quiz(k.c, k.b),
);

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.courseId, required this.blockIndex});
  final int courseId;
  final int blockIndex;
  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _index = 0;
  int? _selected;
  bool _checked = false;
  final Map<int, int> _answers = {};
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(
        _quizProvider((c: widget.courseId, b: widget.blockIndex)));
    return Scaffold(
      body: SafeArea(
        child: quiz.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorRetry(
            message: 'Could not load the quiz.',
            onRetry: () => ref.invalidate(
                _quizProvider((c: widget.courseId, b: widget.blockIndex))),
          ),
          data: (questions) => _build(questions),
        ),
      ),
    );
  }

  Widget _build(List<QuestionModel> questions) {
    if (questions.isEmpty) return const Center(child: Text('No quiz.'));
    final q = questions[_index];
    final progress = (_index + 1) / questions.length;
    final isLast = _index == questions.length - 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                  icon: const Icon(Icons.close, color: AppColors.inkSoft),
                  onPressed: () => context.pop()),
              Expanded(
                child: LinearPercentIndicator(
                  lineHeight: 14,
                  percent: progress,
                  backgroundColor: AppColors.hairline,
                  progressColor: AppColors.saffron,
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
              key: ValueKey(_index),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Question ${_index + 1} of ${questions.length}',
                    style: AppText.bodySoft),
                const SizedBox(height: 8),
                Text(q.prompt, style: AppText.h2),
                const SizedBox(height: 24),
                ...List.generate(q.options.length, (i) => _option(q, i)),
              ],
            ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.08),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: _submitting
              ? const LoadingView()
              : ChunkyButton(
                  label: !_checked
                      ? 'Check'
                      : (isLast ? 'See results' : 'Next'),
                  enabled: _selected != null,
                  color: _checked ? AppColors.leaf : AppColors.saffron,
                  shadowColor:
                      _checked ? AppColors.leafDark : AppColors.saffronDark,
                  onPressed: _selected == null
                      ? null
                      : () => _onAction(questions, q, isLast),
                ),
        ),
      ],
    );
  }

  Widget _option(QuestionModel q, int i) {
    final selected = _selected == i;
    Color border = AppColors.hairline;
    Color bg = Colors.white;
    if (selected && !_checked) {
      border = AppColors.sky;
      bg = AppColors.sky.withValues(alpha: 0.08);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: _checked ? null : () => setState(() => _selected = i),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: border, width: 2.5),
          ),
          child: Text(q.options[i], style: AppText.body),
        ),
      ),
    );
  }

  void _onAction(List<QuestionModel> questions, QuestionModel q, bool isLast) {
    if (!_checked) {
      // Record the answer; we grade server-side on submit.
      _answers[q.id] = _selected!;
      setState(() => _checked = true);
      return;
    }
    if (isLast) {
      _submit(questions);
    } else {
      setState(() {
        _index++;
        _selected = null;
        _checked = false;
      });
    }
  }

  Future<void> _submit(List<QuestionModel> questions) async {
    setState(() => _submitting = true);
    try {
      final res = await ref.read(repositoryProvider).submitQuiz(
            widget.courseId,
            widget.blockIndex,
            _answers,
          );
      await ref.read(authProvider.notifier).refreshUser();
      ref.invalidate(lessonsProvider(widget.courseId));
      if (!mounted) return;
      if (res.passed) {
        await showCelebration(context,
            xp: res.xpEarned,
            title: 'Passed! ${res.score}/${res.total} 🌟');
      } else {
        await _showFail(res);
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _showFail(QuizResult res) {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌱', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text('Almost there!', style: AppText.h2),
            const SizedBox(height: 8),
            Text('You scored ${res.score}/${res.total}. Revise and try again!',
                textAlign: TextAlign.center, style: AppText.bodySoft),
            const SizedBox(height: 20),
            ChunkyButton(
              label: 'OK',
              color: AppColors.sky,
              shadowColor: AppColors.skyDark,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
