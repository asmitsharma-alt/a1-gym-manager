import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/member.dart';
import 'add_member_screen.dart';
import 'member_profile_screen.dart';

class MemberListScreen extends ConsumerWidget {
  const MemberListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(filteredMembersProvider);
    final searchQuery = ref.watch(memberSearchQueryProvider);
    final filter = ref.watch(memberFilterProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.backgroundDark.withValues(alpha: 0.8),
                border: Border(bottom: BorderSide(color: AppColors.primary.withValues(alpha: 0.1))),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.fitness_center, color: AppColors.primary, size: 22),
                  ),
                  SizedBox(width: 12),
                  Text('A1 Gym Manager', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                  Spacer(),
                  IconButton(icon: Icon(Icons.notifications_outlined), onPressed: () {}),
                ],
              ),
            ),

            // Search & Filters
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) => ref.read(memberSearchQueryProvider.notifier).state = v,
                    decoration: InputDecoration(
                      hintText: 'Search members by name or phone...',
                      prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.primary.withValues(alpha: 0.05),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(label: 'All Members', isSelected: filter == 'all',
                          onTap: () => ref.read(memberFilterProvider.notifier).state = 'all'),
                        SizedBox(width: 8),
                        _FilterChip(label: 'Active', isSelected: filter == 'active',
                          onTap: () => ref.read(memberFilterProvider.notifier).state = 'active'),
                        SizedBox(width: 8),
                        _FilterChip(label: 'Expired', isSelected: filter == 'expired',
                          onTap: () => ref.read(memberFilterProvider.notifier).state = 'expired'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Member List
            Expanded(
              child: members.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.group_off, size: 64, color: AppColors.primary.withValues(alpha: 0.3)),
                        SizedBox(height: 16),
                        Text(searchQuery.isNotEmpty ? 'No members found' : 'No members yet',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                        SizedBox(height: 8),
                        Text('Tap + to add your first member',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: members.length,
                    itemBuilder: (context, index) => _MemberCard(member: members[index]),
                  ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddMemberScreen())),
        child: Icon(Icons.add, size: 28),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(9999),
          border: isSelected ? null : Border.all(color: Colors.transparent),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.backgroundDark : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _MemberCard extends ConsumerWidget {
  final Member member;
  const _MemberCard({required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => MemberProfileScreen(memberId: member.id),
        )),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              // Avatar with status
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Text(member.initials,
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 14, height: 14,
                      decoration: BoxDecoration(
                        color: member.isActive ? AppColors.success : AppColors.textMuted,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.backgroundDark, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Row(
                      children: [
                        Text(member.plan,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 1)),
                        Text(' • ', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                        Text('Exp: ${DateFormat('dd MMM yyyy').format(member.expiryDate)}',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: member.isActive
                    ? AppColors.primary.withValues(alpha: 0.2)
                    : Colors.grey.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  member.isActive ? 'Active' : 'Expired',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: member.isActive ? AppColors.primary : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

