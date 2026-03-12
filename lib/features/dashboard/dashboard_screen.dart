import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/stat_card.dart';
import '../members/add_member_screen.dart';
import '../members/expiring_members_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalMembers = ref.watch(totalMembersProvider);
    final activeMembers = ref.watch(activeMembersProvider);
    final expiring = ref.watch(expiringMembersProvider);
    final monthlyRevenue = ref.watch(monthlyRevenueProvider);
    final members = ref.watch(membersProvider);

    final recentMembers = List.of(members)
      ..sort((a, b) => b.joinDate.compareTo(a.joinDate));

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
                      ),
                      child: CircleAvatar(
                        backgroundColor: AppColors.surfaceDark,
                        child: Icon(Icons.person, color: AppColors.primary),
                      ),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('A1 PREMIUM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 2)),
                        Text('Gym Manager', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Spacer(),
                  ],
                ),
              ),
            ),

            // Title
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Executive Dashboard', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                    SizedBox(height: 4),
                    Text('Overview for ${DateFormat('MMMM dd, yyyy').format(DateTime.now())}',
                      style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),

            // Stats Grid
            SliverPadding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  StatCard(icon: Icons.group, label: 'TOTAL MEMBERS', value: NumberFormat('#,###').format(totalMembers)),
                  StatCard(icon: Icons.verified_user, label: 'ACTIVE', value: NumberFormat('#,###').format(activeMembers)),
                  StatCard(icon: Icons.payments, label: 'MONTHLY REVENUE', value: '₹${NumberFormat('#,###').format(monthlyRevenue.toInt())}'),
                  StatCard(icon: Icons.timer_off, label: 'EXPIRING', value: '${expiring.length}',
                    iconColor: AppColors.error, badgeColor: AppColors.error,
                    badge: expiring.isEmpty ? null : '⚠'),
                ],
              ),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('QUICK ACTIONS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 2)),
                    SizedBox(height: 16),
                    _QuickAction(
                      icon: Icons.person_add,
                      label: 'Add New Member',
                      isPrimary: true,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddMemberScreen())),
                    ),
                    SizedBox(height: 12),
                    _QuickAction(
                      icon: Icons.add_card,
                      label: 'New Payment',
                      onTap: () {
                        final navNotifier = ref.read(currentTabProvider.notifier);
                        navNotifier.state = 2;
                      },
                    ),

                  ],
                ),
              ),
            ),



            // Expiry Alerts
            if (expiring.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                  child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExpiringMembersScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.error),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Expiring Soon', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                Text('${expiring.length} member${expiring.length > 1 ? 's' : ''} expiring within 7 days',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: AppColors.error),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Recent Enrollments
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('RECENT ENROLLMENTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 2)),
                    GestureDetector(
                      onTap: () => ref.read(currentTabProvider.notifier).state = 1,
                      child: Text('See all', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: EdgeInsets.fromLTRB(24, 12, 24, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= recentMembers.length || index >= 5) return null;
                    final m = recentMembers[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.05)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                              child: Text(m.initials, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                  Text('${m.plan} • ${DateFormat('MMM dd').format(m.joinDate)}',
                                    style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                                ],
                              ),
                            ),
                            Text('+₹${NumberFormat('#,###').format(m.amount.toInt())}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: recentMembers.length.clamp(0, 5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, this.isPrimary = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isPrimary ? AppColors.primary : AppColors.cardDark,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isPrimary ? null : Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isPrimary ? AppColors.backgroundDark.withValues(alpha: 0.2) : AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: isPrimary ? AppColors.backgroundDark : AppColors.primary, size: 22),
              ),
              SizedBox(width: 16),
              Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: isPrimary ? AppColors.backgroundDark : AppColors.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}



