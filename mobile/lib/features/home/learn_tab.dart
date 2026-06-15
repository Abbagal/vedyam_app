import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../shared/widgets.dart';

class LearnTab extends ConsumerWidget {
  const LearnTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streams = ref.watch(streamsProvider);
    final user = ref.watch(authProvider).valueOrNull;

    return SafeArea(
      child: Column(
        children: [
          _Header(user: user),
          Expanded(
            child: streams.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorRetry(
                message: 'Could not load streams.',
                onRetry: () => ref.invalidate(streamsProvider),
              ),
              data: (list) => RefreshIndicator(
                onRefresh: () async => ref.invalidate(streamsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, i) => _StreamCard(stream: list[i])
                      .animate()
                      .fadeIn(delay: (i * 80).ms)
                      .slideY(begin: 0.15, curve: Curves.easeOut),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.user});
  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.saffron,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Namaste, ${user?.name ?? "friend"} 🙏',
                      style: AppText.h2.copyWith(color: Colors.white)),
                  Text('What shall we learn today?',
                      style: AppText.bodySoft.copyWith(color: Colors.white70)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              StatChip(
                  icon: Icons.local_fire_department,
                  value: '${user?.streakCount ?? 0}',
                  color: AppColors.streak),
              const SizedBox(width: 10),
              StatChip(
                  icon: Icons.bolt,
                  value: '${user?.xp ?? 0} XP',
                  color: AppColors.xp),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreamCard extends StatelessWidget {
  const _StreamCard({required this.stream});
  final StreamModel stream;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      borderColor: stream.colorValue.withValues(alpha: 0.4),
      onTap: () => context.push('/stream/${stream.id}', extra: stream),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: stream.colorValue.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(stream.icon, style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stream.title, style: AppText.title),
                const SizedBox(height: 2),
                Text(stream.description,
                    style: AppText.bodySoft, maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: stream.colorValue),
        ],
      ),
    );
  }
}
