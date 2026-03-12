import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/member.dart';
import '../../shared/widgets/gold_button.dart';
import '../../shared/services/invoice_generator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import '../../shared/services/whatsapp_service.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/payment.dart';
import 'add_member_screen.dart';

class MemberProfileScreen extends ConsumerWidget {
  final String memberId;
  const MemberProfileScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider);
    final member = members.where((m) => m.id == memberId).firstOrNull;
    if (member == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Member Profile')),
        body: Center(child: Text('Member not found')),
      );
    }

    final payments = ref.watch(paymentsProvider)
        .where((p) => p.memberId == memberId)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.primary.withValues(alpha: 0.1))),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back, color: AppColors.textPrimary)),
                  ),
                  Expanded(
                    child: Text('Member Profile', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => AddMemberScreen(editMember: member),
                    )),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.1),
                      ),
                      child: Icon(Icons.edit, color: AppColors.primary, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
                children: [
                  // Profile Card
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 56,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                              backgroundImage: (member.photoPath != null && File(member.photoPath!).existsSync())
                                  ? FileImage(File(member.photoPath!))
                                  : null,
                              child: (member.photoPath == null || !File(member.photoPath!).existsSync())
                                  ? Text(member.initials,
                                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primary))
                                  : null,
                            ),
                            Positioned(
                              bottom: 4, right: 4,
                              child: Container(
                                width: 20, height: 20,
                                decoration: BoxDecoration(
                                  color: member.isActive ? AppColors.success : AppColors.textMuted,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.backgroundDark, width: 3),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Text(member.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(member.isActive ? 'Active Member' : 'Expired',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 1)),
                        ),
                        SizedBox(height: 8),
                        Text('Member since ${DateFormat('MMM yyyy').format(member.joinDate)} • ID: #${member.id.substring(0, 6).toUpperCase()}',
                          style: TextStyle(fontSize: 12, color: AppColors.primary.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),

                  // Membership Details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Membership Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AddMemberScreen(editMember: member),
                        )),
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 14, color: AppColors.primary),
                            SizedBox(width: 4),
                            Text('Edit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      children: [
                        _DetailRow('Current Plan', member.plan),
                        SizedBox(height: 12),
                        _DetailRow('Expiry Date', DateFormat('MMM dd, yyyy').format(member.expiryDate)),
                        SizedBox(height: 12),
                        _DetailRow('Phone', member.phone),
                        if (member.address.isNotEmpty) ...[
                          SizedBox(height: 12),
                          _DetailRow('Address', member.address),
                        ],
                        if (member.notes.isNotEmpty) ...[
                          SizedBox(height: 12),
                          _DetailRow('Notes', member.notes),
                        ],
                        SizedBox(height: 12),
                        Divider(color: AppColors.primary.withValues(alpha: 0.1)),
                        SizedBox(height: 4),
                        _DetailRow('Amount Paid', '₹${NumberFormat('#,###').format(member.amount.toInt())}'),
                      ],
                    ),
                  ),

                  // Payment History
                  SizedBox(height: 32),
                  Text('Recent Payments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  SizedBox(height: 12),
                  if (payments.isEmpty)
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Text('No payments recorded', style: TextStyle(color: AppColors.textMuted))),
                    )
                  else
                    ...payments.take(5).map((p) => Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.receipt_long, color: AppColors.success.withValues(alpha: 0.8), size: 22),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.description, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                                  Text(DateFormat('MMM dd, yyyy').format(p.date),
                                    style: TextStyle(fontSize: 11, color: AppColors.primary.withValues(alpha: 0.6))),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('₹${NumberFormat('#,###').format(p.amount.toInt())}',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                                SizedBox(height: 6),
                                GestureDetector(
                                  onTap: () => _showInvoiceOptions(context, ref, member, p),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.receipt_long, size: 10, color: AppColors.primary),
                                        SizedBox(width: 4),
                                        Text('Receipt', style: TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),

                  // Delete button
                  SizedBox(height: 32),
                  GoldButton(label: 'Renew Membership Now', icon: Icons.event_repeat, onPressed: () {
                    _showRenewBottomSheet(context, ref, member);
                  }),
                  const SizedBox(height: 16),
                  GoldButton(
                    label: 'Send WhatsApp Reminder', 
                    icon: Icons.chat,
                    onPressed: () async {
                      final success = await WhatsAppService.sendExpiryReminder(member);
                      if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Could not open WhatsApp'), backgroundColor: AppColors.error),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.cardDark,
                          title: Text('Delete Member?'),
                          content: Text('Remove ${member.name} permanently?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
                            TextButton(
                              onPressed: () {
                                ref.read(membersProvider.notifier).delete(member.id);
                                Navigator.pop(ctx);
                                Navigator.pop(context);
                              },
                              child: Text('Delete', style: TextStyle(color: AppColors.error)),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text('Delete Member', style: TextStyle(color: AppColors.error, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenewBottomSheet(BuildContext context, WidgetRef ref, Member member) {
    String? selectedPlanId;
    late DateTime newExpiry;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setState) {
            final plans = ref.watch(plansProvider);

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 24, right: 24, top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 16),
                  const Text('Quick Renew', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                  const SizedBox(height: 20),
                  Text('Select Plan to Renew', style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedPlanId,
                    dropdownColor: AppColors.surfaceDark,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.primary.withValues(alpha: 0.05),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: plans.map((p) => DropdownMenuItem(value: p.id, child: Text('${p.name} - ₹${p.amount.toInt()}'))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedPlanId = val;
                          final plan = plans.firstWhere((p) => p.id == val);
                          final currentExpiry = member.expiryDate;
                          final baseDate = currentExpiry.isBefore(DateTime.now()) ? DateTime.now() : currentExpiry;
                          
                          if (plan.durationUnit == 'days') {
                            newExpiry = baseDate.add(Duration(days: plan.durationValue));
                          } else {
                            newExpiry = DateTime(baseDate.year, baseDate.month + plan.durationValue, baseDate.day);
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  if (selectedPlanId != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Amount Details:', style: TextStyle(color: AppColors.primary.withValues(alpha: 0.8), fontSize: 13)),
                              Text('₹${plans.firstWhere((p) => p.id == selectedPlanId).amount.toInt()}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.primary)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('New Expiry:', style: TextStyle(color: AppColors.primary.withValues(alpha: 0.8), fontSize: 13)),
                              Text(DateFormat('dd MMM yyyy').format(newExpiry), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.backgroundDark,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final selectedPlan = plans.firstWhere((p) => p.id == selectedPlanId);
                          
                          // Record Payment
                          final payment = Payment(
                            id: const Uuid().v4(),
                            memberId: member.id,
                            memberName: member.name,
                            amount: selectedPlan.amount,
                            date: DateTime.now(),
                            description: 'Membership Renewed: ${selectedPlan.name}',
                            status: 'Paid',
                          );
                          ref.read(paymentsProvider.notifier).add(payment);
                          
                          // Update Member
                          final updatedMember = member.copyWith(
                            plan: selectedPlan.name,
                            expiryDate: newExpiry,
                            amount: member.amount + selectedPlan.amount,
                          );
                          ref.read(membersProvider.notifier).update(updatedMember);
                          
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${member.name} successfully renewed!'), backgroundColor: AppColors.success));
                        },
                        child: const Text('Confirm & Pay', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showInvoiceOptions(BuildContext context, WidgetRef ref, member, payment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(2)))),
              SizedBox(height: 16),
              Text('Invoice – ${member.name}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.download, color: AppColors.primary),
                title: Text('Download PDF'),
                onTap: () async { Navigator.pop(context); await _processInvoice(context, ref, member, payment, 'download'); },
              ),
              ListTile(
                leading: Icon(Icons.share, color: AppColors.primary),
                title: Text('Share Invoice'),
                onTap: () async { Navigator.pop(context); await _processInvoice(context, ref, member, payment, 'share'); },
              ),
              ListTile(
                leading: Icon(Icons.print, color: AppColors.primary),
                title: Text('Print Invoice'),
                onTap: () async { Navigator.pop(context); await _processInvoice(context, ref, member, payment, 'print'); },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _processInvoice(BuildContext ctx, WidgetRef ref, member, payment, String mode) async {
    if (ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Generating Invoice...'), duration: Duration(seconds: 2)));
    }
    try {
      final gymInfo = ref.read(gymInfoProvider);
      final file = await generateInvoicePDF(member, payment, gymInfo: gymInfo);
      if (ctx.mounted) ScaffoldMessenger.of(ctx).clearSnackBars();

      if (mode == 'download') {
        if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Saved: ${file.path.split('/').last}'), backgroundColor: AppColors.success));
      } else if (mode == 'share') {
        await Share.shareXFiles([XFile(file.path)], subject: 'A1 Gym – Invoice for ${member.name}');
      } else if (mode == 'print') {
        await Printing.layoutPdf(onLayout: (_) async => file.readAsBytes(), name: file.path.split('/').last);
      }
    } catch (e) {
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).clearSnackBars();
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error));
      }
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: AppColors.primary.withValues(alpha: 0.6))),
        SizedBox(width: 16),
        Flexible(child: Text(value, style: TextStyle(fontWeight: FontWeight.w500), textAlign: TextAlign.right)),
      ],
    );
  }
}

