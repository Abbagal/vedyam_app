import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../shared/widgets.dart';

class SadhanaScreen extends ConsumerWidget {
  const SadhanaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(sadhanaProvider);
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [const Text('🪷  '), Text('Sadhana', style: AppText.title)],
        ),
      ),
      body: activities.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorRetry(
          message: 'Could not load activities.',
          onRetry: () => ref.invalidate(sadhanaProvider),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(sadhanaProvider);
            ref.invalidate(leaderboardProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StreakBanner(streak: user?.streakCount ?? 0),
              const SizedBox(height: 20),
              Text('Daily practice', style: AppText.h2),
              const SizedBox(height: 12),
              ...list.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ActivityCard(activity: e.value)
                        .animate()
                        .fadeIn(delay: (e.key * 70).ms),
                  )),
              const SizedBox(height: 20),
              Text('Friends leaderboard', style: AppText.h2),
              const SizedBox(height: 12),
              const _Leaderboard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  const _StreakBanner({required this.streak});
  final int streak;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient:
            const LinearGradient(colors: [AppColors.streak, AppColors.marigold]),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 48)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$streak day streak',
                  style: AppText.h1.copyWith(color: Colors.white)),
              Text('Keep your practice alive!',
                  style: AppText.bodySoft.copyWith(color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends ConsumerStatefulWidget {
  const _ActivityCard({required this.activity});
  final SadhanaActivityModel activity;
  @override
  ConsumerState<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends ConsumerState<_ActivityCard> {
  bool _busy = false;

  static const _icons = {
    'chanting': '🕉️',
    'meditation': '🧘',
    'reflection': '🙏',
  };

  Future<void> _complete() async {
    setState(() => _busy = true);
    try {
      await ref.read(repositoryProvider).completeSadhana(widget.activity.id);
      await ref.read(authProvider.notifier).refreshUser();
      ref.invalidate(sadhanaProvider);
      ref.invalidate(leaderboardProvider);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.activity;
    final done = a.doneToday;
    return SoftCard(
      borderColor: done ? AppColors.leaf : AppColors.hairline,
      child: Row(
        children: [
          Text(_icons[a.type] ?? '🪷', style: const TextStyle(fontSize: 34)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title, style: AppText.title),
                Text('${a.durationMinutes} min · +${a.points} pts',
                    style: AppText.bodySoft),
              ],
            ),
          ),
          if (done)
            const Icon(Icons.check_circle, color: AppColors.leaf, size: 32)
          else
            SizedBox(
              width: 96,
              child: _busy
                  ? const LoadingView()
                  : ChunkyButton(
                      label: 'Do',
                      color: AppColors.leaf,
                      shadowColor: AppColors.leafDark,
                      onPressed: _complete,
                    ),
            ),
        ],
      ),
    );
  }
}

class _Leaderboard extends ConsumerWidget {
  const _Leaderboard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(leaderboardProvider);
    return board.when(
      loading: () => const LoadingView(),
      error: (e, _) => const SizedBox.shrink(),
      data: (list) => SoftCard(
        child: Column(
          children: list.isEmpty
              ? [Text('No friends yet — invite some!', style: AppText.bodySoft)]
              : List.generate(list.length, (i) {
                  final e = list[i];
                  final medal = ['🥇', '🥈', '🥉'];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(i < 3 ? medal[i] : '${i + 1}',
                              style: AppText.title),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(e.name, style: AppText.body)),
                        const Icon(Icons.local_fire_department,
                            color: AppColors.streak, size: 18),
                        Text(' ${e.streakCount}',
                            style: AppText.body.copyWith(color: AppColors.streak)),
                      ],
                    ),
                  );
                }),
        ),
      ),
    );
  }
}
