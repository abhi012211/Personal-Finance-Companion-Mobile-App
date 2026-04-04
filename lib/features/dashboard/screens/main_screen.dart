import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/navigation_provider.dart';
import 'home_screen.dart';
import '../../insights/screens/insights_screen.dart';
import '../../goals/screens/goals_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../transactions/screens/history_screen.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationProvider);

    final List<Widget> screens = [
      const HomeScreen(),
      const HistoryScreen(),
      const InsightsScreen(),
      const GoalsScreen(),
      const SettingsScreen(),
    ];

    return PopScope(
      canPop: !ref.read(navigationProvider.notifier).canPop,
      onPopInvoked: (didPop) {
        if (didPop) return;
        
        // Try to go back in history
        final handled = ref.read(navigationProvider.notifier).goBack();
        if (!handled) {
          // If not handled (shouldn't happen with canPop logic, but as safeguard), 
          // we could potentially exit or do nothing
        }
      },
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeInOut,
          switchOutCurve: Curves.easeInOut,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Container(
            key: ValueKey<int>(selectedIndex),
            child: screens[selectedIndex],
          ),
        ),
        bottomNavigationBar: _buildBottomNav(context, ref, selectedIndex),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, WidgetRef ref, int selectedIndex) {
    return BottomAppBar(
      color: AppColors.background,
      elevation: 8,
      height: 70,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(ref, LucideIcons.home, 'Home', 0, selectedIndex == 0),
          _buildNavItem(ref, LucideIcons.list, 'History', 1, selectedIndex == 1),
          _buildNavItem(ref, LucideIcons.pieChart, 'Insights', 2, selectedIndex == 2),
          _buildNavItem(ref, LucideIcons.trophy, 'Goals', 3, selectedIndex == 3),
          _buildNavItem(ref, LucideIcons.settings, 'Settings', 4, selectedIndex == 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(WidgetRef ref, IconData icon, String label, int index, bool isActive) {
    return InkWell(
      onTap: () => ref.read(navigationProvider.notifier).setIndex(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? AppColors.primary : AppColors.textTertiary, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: isActive ? AppColors.primary : AppColors.textTertiary,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
