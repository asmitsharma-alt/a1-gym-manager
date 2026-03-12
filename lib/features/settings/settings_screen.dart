import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/models/member.dart';
import '../../data/models/payment.dart';
import '../../data/models/plan.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/theme_manager.dart';
import '../invoices/invoice_history_screen.dart';
import '../plans/plans_screen.dart';

// Removed local gymInfoProvider

// ── Screen ─────────────────────────────────────────────────────────────────────
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gymInfo = ref.watch(gymInfoProvider);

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
                  IconButton(
                    icon: Icon(Icons.arrow_back),
                    onPressed: () {},
                  ),
                  SizedBox(width: 8),
                  Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  // Account & Gym
                  _SectionTitle('ACCOUNT & GYM'),
                  SizedBox(height: 12),
                  _SettingsGroup(children: [
                    _SettingsItem(
                      icon: Icons.fitness_center,
                      title: 'Gym Info',
                      subtitle: gymInfo['name'] ?? 'A1 Premium Gym',
                      onTap: () => _showGymInfoDialog(context, ref, gymInfo),
                    ),
                    Divider(color: AppColors.primary.withValues(alpha: 0.1), height: 1),
                    _SettingsItem(
                      icon: Icons.card_membership,
                      title: 'Membership Plans',
                      subtitle: 'Manage subscription tiers and pricing',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => PlansScreen(),
                        ));
                      },
                    ),
                  ]),

                  SizedBox(height: 32),

                  // Preferences
                  _SectionTitle('PREFERENCES'),
                  SizedBox(height: 12),
                  _SettingsGroup(children: [
                    _SettingsItem(
                      icon: Icons.palette,
                      title: 'App Theme',
                      subtitle: 'Choose your color preference',
                      onTap: () => _showThemeDialog(context, ref),
                    ),
                  ]),

                  SizedBox(height: 32),

                  // Billing & Invoices
                  _SectionTitle('BILLING & INVOICES'),
                  SizedBox(height: 12),
                  _SettingsGroup(children: [
                    _SettingsItem(
                      icon: Icons.receipt_long,
                      title: 'Invoice History',
                      subtitle: 'View past generated invoices',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => InvoiceHistoryScreen(),
                        ));
                      },
                    ),
                  ]),

                  SizedBox(height: 32),

                  // Data Management
                  _SectionTitle('DATA MANAGEMENT'),
                  SizedBox(height: 12),
                  _SettingsGroup(children: [
                    _SettingsItem(
                      icon: Icons.restore,
                      title: 'Restore Data',
                      subtitle: 'Restore from a backup JSON file',
                      onTap: () => _restoreData(context, ref),
                    ),
                    Divider(color: AppColors.primary.withValues(alpha: 0.05), height: 1),
                    _SettingsItem(
                      icon: Icons.cloud_upload,
                      title: 'Backup Data',
                      subtitle: 'Save data to local storage',
                      onTap: () => _backupData(context, ref),
                    ),
                    Divider(color: AppColors.primary.withValues(alpha: 0.05), height: 1),
                    _SettingsItem(
                      icon: Icons.download,
                      title: 'Export Data',
                      subtitle: 'Download data in CSV format',
                      onTap: () => _exportCsv(context, ref),
                    ),
                  ]),

                  SizedBox(height: 32),

                  // App Info
                  Center(
                    child: Text('A1 GYM MANAGER ${AppConstants.appVersion}',
                      style: TextStyle(fontSize: 10, color: AppColors.textMuted, letterSpacing: 2)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: Row(
          children: [
            Icon(Icons.palette, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text('App Theme'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppTheme.values.map((theme) {
            final isSelected = currentTheme == theme;
            return ListTile(
              title: Text(_formatThemeName(theme.name)),
              trailing: isSelected ? Icon(Icons.check, color: AppColors.primary) : null,
              onTap: () {
                ref.read(themeProvider.notifier).setTheme(theme);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  String _formatThemeName(String name) {
    switch (name) {
      case 'darkPremium': return 'Dark Premium';
      case 'darkBlue': return 'Dark Blue';
      case 'lightMinimal': return 'Light Minimal';
      case 'darkRed': return 'Dark Red';
      default: return name;
    }
  }

  void _showGymInfoDialog(BuildContext context, WidgetRef ref, Map<String, String> current) {
    final nameCtrl = TextEditingController(text: current['name'] ?? '');
    final locationCtrl = TextEditingController(text: current['location'] ?? '');
    final contactCtrl = TextEditingController(text: current['contact'] ?? '');
    final emailCtrl = TextEditingController(text: current['email'] ?? '');
    final gstCtrl = TextEditingController(text: current['gst'] ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: Row(
          children: [
            Icon(Icons.fitness_center, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text('Gym Info'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Gym Name',
                  prefixIcon: Icon(Icons.store, size: 18),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: locationCtrl,
                decoration: InputDecoration(
                  labelText: 'Location / Branch',
                  prefixIcon: Icon(Icons.location_on, size: 18),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: contactCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Contact Number',
                  prefixIcon: Icon(Icons.phone, size: 18),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email, size: 18),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: gstCtrl,
                decoration: InputDecoration(
                  labelText: 'GST Number',
                  prefixIcon: Icon(Icons.receipt, size: 18),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
          ElevatedButton.icon(
            icon: Icon(Icons.save, size: 16),
            label: Text('Save'),
            onPressed: () {
              ref.read(gymInfoProvider.notifier).update({
                'name': nameCtrl.text.trim().isEmpty ? 'A1 Premium Gym' : nameCtrl.text.trim(),
                'location': locationCtrl.text.trim(),
                'contact': contactCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
                'gst': gstCtrl.text.trim(),
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gym info updated!'), backgroundColor: AppColors.success),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    try {
      final members = ref.read(membersProvider);
      if (members.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No members to export'), backgroundColor: AppColors.cardDark),
          );
        }
        return;
      }

      final rows = <List<String>>[
        ['ID', 'Name', 'Phone', 'Address', 'Plan', 'Amount', 'Join Date', 'Expiry Date', 'Status', 'Notes'],
        ...members.map((m) => [
          m.id.substring(0, 8),
          m.name, m.phone, m.address, m.plan,
          m.amount.toStringAsFixed(0),
          '${m.joinDate.day}/${m.joinDate.month}/${m.joinDate.year}',
          '${m.expiryDate.day}/${m.expiryDate.month}/${m.expiryDate.year}',
          m.isActive ? 'Active' : 'Expired',
          m.notes,
        ]),
      ];

      final csvData = ListToCsvConverter().convert(rows);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/a1_gym_members_export.csv');
      await file.writeAsString(csvData);

      await Share.shareXFiles([XFile(file.path)], text: 'A1 Gym - Members Export');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV exported successfully!'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _backupData(BuildContext context, WidgetRef ref) async {
    try {
      final members = ref.read(membersProvider);
      final payments = ref.read(paymentsProvider);
      final plans = ref.read(plansProvider);

      final backup = {
        'timestamp': DateTime.now().toIso8601String(),
        'members': members.map((m) => {
          'id': m.id, 'name': m.name, 'phone': m.phone, 'address': m.address,
          'plan': m.plan, 'amount': m.amount,
          'joinDate': m.joinDate.toIso8601String(),
          'expiryDate': m.expiryDate.toIso8601String(),
          'notes': m.notes,
        }).toList(),
        'payments': payments.map((p) => {
          'id': p.id, 'memberId': p.memberId, 'memberName': p.memberName,
          'amount': p.amount, 'date': p.date.toIso8601String(),
          'description': p.description, 'status': p.status,
        }).toList(),
        'plans': plans.map((p) => {
          'id': p.id, 'name': p.name, 'durationValue': p.durationValue, 'durationUnit': p.durationUnit,
          'amount': p.amount, 'description': p.description, 'features': p.features, 'isPopular': p.isPopular,
        }).toList(),
      };

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/a1_gym_backup.json');
      await file.writeAsString(jsonEncode(backup));

      await Share.shareXFiles([XFile(file.path)], text: 'A1 Gym - Data Backup');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup ready for saving!'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _restoreData(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      
      if (result == null || result.files.isEmpty) return;
      
      final file = File(result.files.single.path!);
      final dataStr = await file.readAsString();
      final Map<String, dynamic> data = jsonDecode(dataStr);
      
      final membersList = data['members'] as List<dynamic>? ?? [];
      final paymentsList = data['payments'] as List<dynamic>? ?? [];
      final plansList = data['plans'] as List<dynamic>? ?? [];
      
      // Parse data
      final members = membersList.map((m) => Member(
        id: m['id'],
        name: m['name'],
        phone: m['phone'],
        address: m['address'] ?? '',
        plan: m['plan'],
        amount: (m['amount'] as num).toDouble(),
        joinDate: DateTime.parse(m['joinDate']),
        expiryDate: DateTime.parse(m['expiryDate']),
        notes: m['notes'] ?? '',
      )).toList();
      
      final payments = paymentsList.map((p) => Payment(
        id: p['id'],
        memberId: p['memberId'],
        memberName: p['memberName'],
        amount: (p['amount'] as num).toDouble(),
        date: DateTime.parse(p['date']),
        description: p['description'] ?? '',
        status: p['status'] ?? 'paid',
      )).toList();
      
      final plans = plansList.map((p) => Plan(
        id: p['id'],
        name: p['name'],
        durationValue: p['durationValue'],
        durationUnit: p['durationUnit'],
        amount: (p['amount'] as num).toDouble(),
        description: p['description'] ?? '',
        features: (p['features'] as List<dynamic>?)?.cast<String>() ?? [],
        isPopular: p['isPopular'] ?? false,
      )).toList();
      
      // Clear existing and Restore
      final memberRepo = ref.read(memberRepositoryProvider);
      await memberRepo.clear();
      await memberRepo.addAll(members);
      
      final paymentRepo = ref.read(paymentRepositoryProvider);
      await paymentRepo.clear();
      await paymentRepo.addAll(payments);
      
      final planRepo = ref.read(planRepositoryProvider);
      await planRepo.clear();
      await planRepo.addAll(plans);
      
      // Refresh memory providers
      ref.read(membersProvider.notifier).refresh();
      ref.read(paymentsProvider.notifier).refresh();
      ref.read(plansProvider.notifier).refresh();
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Data restored successfully!'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Failed to restore data: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Text(title,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: 2)),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _SettingsItem({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

