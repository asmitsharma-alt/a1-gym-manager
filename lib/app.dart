import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../core/providers/app_providers.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/members/member_list_screen.dart';
import '../features/payments/payments_screen.dart';
import '../features/settings/settings_screen.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(currentTabProvider);

    final screens = [
      DashboardScreen(),
      MemberListScreen(),
      PaymentsScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentTab,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardDark.withValues(alpha: 0.95),
          border: Border(top: BorderSide(color: AppColors.primary.withValues(alpha: 0.1))),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.grid_view_rounded, label: 'Dashboard', index: 0,
                  isSelected: currentTab == 0, onTap: () => ref.read(currentTabProvider.notifier).state = 0),
                _NavItem(icon: Icons.group, label: 'Members', index: 1,
                  isSelected: currentTab == 1, onTap: () => ref.read(currentTabProvider.notifier).state = 1),
                _NavItem(icon: Icons.account_balance_wallet, label: 'Finances', index: 2,
                  isSelected: currentTab == 2, onTap: () => ref.read(currentTabProvider.notifier).state = 2),
                _NavItem(icon: Icons.settings, label: 'Settings', index: 3,
                  isSelected: currentTab == 3, onTap: () => ref.read(currentTabProvider.notifier).state = 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon, required this.label, required this.index,
    required this.isSelected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24,
              color: isSelected ? AppColors.primary : AppColors.textMuted),
            SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textMuted,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

