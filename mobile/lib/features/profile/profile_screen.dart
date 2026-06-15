import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../providers.dart';
import '../../shared/widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: Text('Profile', style: AppText.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 10),
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.saffron.withValues(alpha: 0.15),
              child: const Text('🧒', style: TextStyle(fontSize: 48)),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(user?.name ?? 'Learner', style: AppText.h1)),
          Center(child: Text(user?.email ?? '', style: AppText.bodySoft)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _StatBox(
                    label: 'XP',
                    value: '${user?.xp ?? 0}',
                    icon: Icons.bolt,
                    color: AppColors.xp),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                    label: 'Streak',
                    value: '${user?.streakCount ?? 0}',
                    icon: Icons.local_fire_department,
                    color: AppColors.streak),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SoftCard(
            child: Column(
              children: [
                _row(Icons.shield_outlined, 'Child-safe mode', 'On'),
                const Divider(),
                _row(Icons.family_restroom, 'Parent dashboard', 'Coming soon'),
                const Divider(),
                _row(Icons.notifications_outlined, 'Reminders', 'Coming soon'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ChunkyButton(
            label: 'Log out',
            color: AppColors.coral,
            shadowColor: AppColors.coralDark,
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String trailing) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.inkSoft),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppText.body)),
          Text(trailing, style: AppText.bodySoft),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
  final String label, value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: AppText.h1.copyWith(color: color)),
          Text(label, style: AppText.bodySoft),
        ],
      ),
    );
  }
}
