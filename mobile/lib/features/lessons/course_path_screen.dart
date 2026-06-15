import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../shared/widgets.dart';

class CoursePathScreen extends ConsumerWidget {
  const CoursePathScreen({super.key, required this.course});
  final CourseModel course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessons = ref.watch(lessonsProvider(course.id));

    return Scaffold(
      appBar: AppBar(title: Text(course.title, style: AppText.title)),
      body: lessons.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorRetry(
          message: 'Could not load lessons.',
          onRetry: () => ref.invalidate(lessonsProvider(course.id)),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(lessonsProvider(course.id)),
          child: _Path(course: course, lessons: list, ref: ref),
        ),
      ),
    );
  }
}

class _Path extends StatelessWidget {
  const _Path({required this.course, required this.lessons, required this.ref});
  final CourseModel course;
  final List<LessonModel> lessons;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    // Group lessons by block, build a flat list of path nodes.
    final blocks = <int, List<LessonModel>>{};
    for (final l in lessons) {
      blocks.putIfAbsent(l.blockIndex, () => []).add(l);
    }
    final sortedBlocks = blocks.keys.toList()..sort();

    final nodes = <Widget>[];
    int seq = 0;
    for (final b in sortedBlocks) {
      final blockLessons = blocks[b]!..sort((a, c) => a.order.compareTo(c.order));
      for (final lesson in blockLessons) {
        nodes.add(_LessonNode(lesson: lesson, seq: seq++));
      }
      final allDone = blockLessons.every((l) => l.isCompleted);
      nodes.add(_GateNode(
        course: course,
        blockIndex: b,
        enabled: allDone,
        ref: ref,
        seq: seq++,
      ));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24),
      children: nodes,
    );
  }
}

/// A circular lesson node that sways left/right to form a winding path.
class _LessonNode extends StatelessWidget {
  const _LessonNode({required this.lesson, required this.seq});
  final LessonModel lesson;
  final int seq;

  @override
  Widget build(BuildContext context) {
    final sway = math.sin(seq * 0.9) * 80;
    final locked = lesson.isLocked;
    final completed = lesson.isCompleted;

    final color = completed
        ? AppColors.leaf
        : locked
            ? AppColors.locked
            : AppColors.saffron;
    final shadow = completed
        ? AppColors.leafDark
        : locked
            ? const Color(0xFFBDBDBD)
            : AppColors.saffronDark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Transform.translate(
        offset: Offset(sway, 0),
        child: Center(
          child: Column(
            children: [
              _NodeButton(
                color: color,
                shadow: shadow,
                icon: completed
                    ? Icons.check
                    : locked
                        ? Icons.lock
                        : Icons.play_arrow_rounded,
                onTap: locked
                    ? null
                    : () => context.push('/lesson/${lesson.id}'),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 130,
                child: Text(lesson.title,
                    textAlign: TextAlign.center,
                    style: AppText.bodySoft.copyWith(
                        color: locked ? AppColors.inkSoft : AppColors.ink)),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (seq * 60).ms).scale(begin: const Offset(0.8, 0.8));
  }
}

/// The revise + quiz gate at the end of a block.
class _GateNode extends StatelessWidget {
  const _GateNode({
    required this.course,
    required this.blockIndex,
    required this.enabled,
    required this.ref,
    required this.seq,
  });
  final CourseModel course;
  final int blockIndex;
  final bool enabled;
  final WidgetRef ref;
  final int seq;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
      child: SoftCard(
        color: enabled ? Colors.white : AppColors.cloud,
        borderColor: enabled ? AppColors.marigold : AppColors.hairline,
        child: Column(
          children: [
            Row(
              children: [
                const Text('🪷', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    enabled
                        ? 'Revise & test this section'
                        : 'Finish the lessons above to unlock',
                    style: AppText.body,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChunkyButton(
                    label: 'Revise',
                    icon: Icons.chat_bubble_outline,
                    color: AppColors.sky,
                    shadowColor: AppColors.skyDark,
                    enabled: enabled,
                    onPressed: enabled
                        ? () => context.push('/revise/${course.id}',
                            extra: course.title)
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChunkyButton(
                    label: 'Quiz',
                    icon: Icons.quiz_outlined,
                    enabled: enabled,
                    onPressed: enabled
                        ? () async {
                            await context
                                .push('/quiz/${course.id}/$blockIndex');
                            ref.invalidate(lessonsProvider(course.id));
                          }
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (seq * 60).ms);
  }
}

class _NodeButton extends StatelessWidget {
  const _NodeButton({
    required this.color,
    required this.shadow,
    required this.icon,
    this.onTap,
  });
  final Color color;
  final Color shadow;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: shadow, offset: const Offset(0, 5), blurRadius: 0),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 34),
      ),
    );
  }
}
