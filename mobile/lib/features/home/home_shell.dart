import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../explore/explore_screen.dart';
import '../listen/listen_screen.dart';
import '../profile/profile_screen.dart';
import '../sadhana/sadhana_screen.dart';
import 'learn_tab.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});
  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _tabs = [
    LearnTab(),
    ExploreScreen(),
    ListenScreen(),
    SadhanaScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.hairline, width: 2)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: AppColors.saffron.withValues(alpha: 0.15),
            labelTextStyle: WidgetStateProperty.all(AppText.bodySoft.copyWith(fontSize: 11)),
          ),
          child: NavigationBar(
            height: 64,
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school, color: AppColors.saffron),
                  label: 'Learn'),
              NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore, color: AppColors.sky),
                  label: 'Explore'),
              NavigationDestination(
                  icon: Icon(Icons.headphones_outlined),
                  selectedIcon: Icon(Icons.headphones, color: AppColors.lotus),
                  label: 'Listen'),
              NavigationDestination(
                  icon: Icon(Icons.self_improvement_outlined),
                  selectedIcon:
                      Icon(Icons.self_improvement, color: AppColors.leaf),
                  label: 'Sadhana'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person, color: AppColors.marigold),
                  label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}
