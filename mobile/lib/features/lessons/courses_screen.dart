import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../shared/widgets.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key, required this.stream});
  final StreamModel stream;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider(stream.id));
    return Scaffold(
      appBar: AppBar(
        title: Text('${stream.icon}  ${stream.title}', style: AppText.title),
      ),
      body: courses.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorRetry(
          message: 'Could not load courses.',
          onRetry: () => ref.invalidate(coursesProvider(stream.id)),
        ),
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, i) => _CourseCard(course: list[i], color: stream.colorValue)
              .animate()
              .fadeIn(delay: (i * 80).ms)
              .slideX(begin: 0.1),
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.color});
  final CourseModel course;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      borderColor: color.withValues(alpha: 0.4),
      onTap: () => context.push('/course/${course.id}', extra: course),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(course.title, style: AppText.title)),
              if (course.progress >= 1.0)
                const Icon(Icons.verified, color: AppColors.leaf),
            ],
          ),
          const SizedBox(height: 2),
          Text(course.theme, style: AppText.bodySoft),
          const SizedBox(height: 12),
          LinearPercentIndicator(
            padding: EdgeInsets.zero,
            lineHeight: 12,
            percent: course.progress.clamp(0, 1),
            backgroundColor: AppColors.hairline,
            progressColor: color,
            barRadius: const Radius.circular(8),
            animation: true,
          ),
          const SizedBox(height: 6),
          Text('${course.completedCount}/${course.lessonCount} lessons',
              style: AppText.bodySoft.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
