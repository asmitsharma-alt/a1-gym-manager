import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/member.dart';
import '../../shared/services/whatsapp_service.dart';
import 'member_profile_screen.dart';

class ExpiringMembersScreen extends ConsumerStatefulWidget {
  const ExpiringMembersScreen({super.key});

  @override
  ConsumerState<ExpiringMembersScreen> createState() => _ExpiringMembersScreenState();
}

class _ExpiringMembersScreenState extends ConsumerState<ExpiringMembersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final in3Days = ref.watch(expiringIn3DaysProvider);
    final today = ref.watch(expiringTodayProvider);
    final expired = ref.watch(alreadyExpiredProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expiring Members'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'In 3 Days (${in3Days.length})'),
            Tab(text: 'Today (${today.length})'),
            Tab(text: 'Expired (${expired.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ListTab(members: in3Days, emptyMessage: 'No members expiring in 3 days.'),
          _ListTab(members: today, emptyMessage: 'No members expiring today.'),
          _ListTab(members: expired, emptyMessage: 'No expired members.'),
        ],
      ),
    );
  }
}

class _ListTab extends StatelessWidget {
  final List<Member> members;
  final String emptyMessage;
  const _ListTab({required this.members, required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return Center(
        child: Text(emptyMessage, style: TextStyle(color: AppColors.textMuted)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final m = members[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => MemberProfileScreen(memberId: m.id),
            )),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Text(m.initials, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text('Exp: ${DateFormat('dd MMM yyyy').format(m.expiryDate)}',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.chat, color: AppColors.primary, size: 20),
                    onPressed: () async {
                      await WhatsAppService.sendExpiryReminder(m);
                    },
                    tooltip: 'Send WhatsApp Reminder',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
