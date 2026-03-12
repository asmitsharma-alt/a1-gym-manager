import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/payment.dart';
import '../../data/models/invoice.dart';
import '../../shared/services/invoice_generator.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  int _selectedMonth = DateTime.now().month;
  final int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final allPayments = ref.watch(paymentsProvider);
    final monthPayments = allPayments
        .where((p) => p.date.year == _selectedYear && p.date.month == _selectedMonth)
        .toList();
    final totalRevenue = allPayments.where((p) => p.isPaid).fold<double>(0, (sum, p) => sum + p.amount);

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
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.1),
                    ),
                    child: Icon(Icons.payments, color: AppColors.primary, size: 22),
                  ),
                  SizedBox(width: 12),
                  Text('Payments', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.currency_rupee, size: 13, color: AppColors.primary),
                        Text(NumberFormat('#,###').format(totalRevenue.toInt()),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  // Filter Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Payment History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _selectedMonth,
                            isDense: true,
                            dropdownColor: AppColors.cardDark,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                            icon: Icon(Icons.expand_more, size: 18, color: AppColors.textMuted),
                            items: List.generate(12, (i) => DropdownMenuItem(
                              value: i + 1,
                              child: Text(DateFormat('MMMM yyyy').format(DateTime(_selectedYear, i + 1))),
                            )),
                            onChanged: (v) => setState(() => _selectedMonth = v!),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16),

                  if (monthPayments.isEmpty)
                    Container(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.receipt_long, size: 48, color: AppColors.primary.withValues(alpha: 0.3)),
                            SizedBox(height: 12),
                            Text('No payments this month', style: TextStyle(color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    )
                  else
                    ...monthPayments.map((p) => _PaymentItem(
                      payment: p,
                      onInvoiceTap: () => _showInvoiceSheet(context, p),
                    )),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddPaymentDialog(context),
        child: Icon(Icons.add, size: 28),
      ),
    );
  }

  // ── Invoice Action Bottom Sheet ───────────────────────────────────────────
  void _showInvoiceSheet(BuildContext context, Payment payment) {
    final members = ref.read(membersProvider);
    final member = members.where((m) => m.id == payment.memberId).firstOrNull;
    if (member == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Member not found for this payment.')),
      );
      return;
    }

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
              // Handle
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(2)))),
              SizedBox(height: 16),

              // Title row
              Row(children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.receipt_long, color: AppColors.primary, size: 22),
                ),
                SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Invoice – ${member.name}',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('₹${NumberFormat('#,###').format(payment.amount.toInt())} • ${DateFormat('dd MMM yyyy').format(payment.date)}',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ]),
              ]),

              SizedBox(height: 20),
              Divider(color: AppColors.primary.withValues(alpha: 0.1)),
              SizedBox(height: 8),

              // Download
              _InvoiceAction(
                icon: Icons.download_rounded,
                label: 'Download PDF',
                subtitle: 'Save invoice to device storage',
                onTap: () async {
                  Navigator.pop(context);
                  await _invoiceAction(context, payment, _InvoiceMode.download);
                },
              ),
              SizedBox(height: 8),

              // Share
              _InvoiceAction(
                icon: Icons.share_rounded,
                label: 'Share Invoice',
                subtitle: 'Send PDF via WhatsApp, Email, etc.',
                onTap: () async {
                  Navigator.pop(context);
                  await _invoiceAction(context, payment, _InvoiceMode.share);
                },
              ),
              SizedBox(height: 8),

              // Print
              _InvoiceAction(
                icon: Icons.print_rounded,
                label: 'Print Invoice',
                subtitle: 'Send to a connected printer',
                onTap: () async {
                  Navigator.pop(context);
                  await _invoiceAction(context, payment, _InvoiceMode.print);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _invoiceAction(BuildContext ctx, Payment payment, _InvoiceMode mode) async {
    final members = ref.read(membersProvider);
    final gymInfo = ref.read(gymInfoProvider);
    final member = members.where((m) => m.id == payment.memberId).firstOrNull;
    if (member == null) return;

    // Show loading
    if (ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Row(children: [
            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
            SizedBox(width: 12),
            Text(mode == _InvoiceMode.print ? 'Preparing print...' : 'Generating PDF invoice…'),
          ]),
          duration: Duration(seconds: 30),
          backgroundColor: AppColors.cardDark,
        ),
      );
    }

    try {
      final file = await generateInvoicePDF(member, payment, gymInfo: gymInfo);

      if (ctx.mounted) ScaffoldMessenger.of(ctx).clearSnackBars();

      switch (mode) {
        case _InvoiceMode.download:
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text('✅ Saved: ${file.path.split('/').last}'),
                backgroundColor: AppColors.success,
                duration: Duration(seconds: 4),
              ),
            );
          }
          break;
        case _InvoiceMode.share:
          await Share.shareXFiles(
            [XFile(file.path)],
            subject: 'A1 Gym – Invoice for ${member.name}',
            text: 'Please find your payment invoice attached.',
          );
          break;
        case _InvoiceMode.print:
          await Printing.layoutPdf(
            onLayout: (_) async => file.readAsBytes(),
            name: file.path.split('/').last,
          );
          break;
      }
    } catch (e) {
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).clearSnackBars();
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _showAddPaymentDialog(BuildContext context) {
    final members = ref.read(membersProvider);
    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Add members first before recording payments'), backgroundColor: AppColors.cardDark),
      );
      return;
    }

    String selectedMemberId = members.first.id;
    final plans = ref.read(plansProvider);
    String? selectedPlanId;
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String status = 'paid';

    void onPlanChanged(String? planId, StateSetter setState) {
      if (planId == null) return;
      final plan = plans.firstWhere((p) => p.id == planId, orElse: () => plans.first);
      setState(() {
        selectedPlanId = planId;
        amountCtrl.text = plan.amount.toStringAsFixed(0);
        if (descCtrl.text.isEmpty) descCtrl.text = '${plan.name} Membership';
      });
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppColors.cardDark,
          title: Text('Record Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedMemberId,
                  items: members.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name))).toList(),
                  onChanged: (v) => setState(() => selectedMemberId = v!),
                  decoration: InputDecoration(labelText: 'Member'),
                  dropdownColor: AppColors.cardDark,
                ),
                SizedBox(height: 12),
                if (plans.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: selectedPlanId,
                    hint: Text('Select a Plan (Auto-fills amount & expiry)'),
                    items: plans.map((p) => DropdownMenuItem(
                      value: p.id,
                      child: Text('${p.name} (₹${p.amount.toInt()} / ${p.durationLabel})'),
                    )).toList(),
                    onChanged: (v) => onPlanChanged(v, setState),
                    decoration: InputDecoration(labelText: 'Membership Plan'),
                    dropdownColor: AppColors.cardDark,
                  ),
                  SizedBox(height: 12),
                ],
                TextField(controller: amountCtrl, decoration: InputDecoration(labelText: 'Amount', prefixText: '₹'),
                  keyboardType: TextInputType.number),
                SizedBox(height: 12),
                TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Description')),
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  items: [
                    DropdownMenuItem(value: 'paid', child: Text('Paid')),
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'failed', child: Text('Failed')),
                  ],
                  onChanged: (v) => setState(() => status = v!),
                  decoration: InputDecoration(labelText: 'Status'),
                  dropdownColor: AppColors.cardDark,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final member = members.firstWhere((m) => m.id == selectedMemberId);
                final payment = Payment(
                  id: Uuid().v4(),
                  memberId: member.id,
                  memberName: member.name,
                  amount: double.tryParse(amountCtrl.text) ?? 0,
                  date: DateTime.now(),
                  description: descCtrl.text.trim().isEmpty ? '${member.plan} Payment' : descCtrl.text.trim(),
                  status: status,
                );
                ref.read(paymentsProvider.notifier).add(payment);
                
                // Update member expiry if a plan was selected and payment is paid
                if (payment.isPaid && selectedPlanId != null) {
                  final plan = plans.firstWhere((p) => p.id == selectedPlanId);
                  
                  DateTime baseDate = member.expiryDate.isAfter(DateTime.now()) 
                      ? member.expiryDate 
                      : DateTime.now();
                      
                  DateTime newExpiry;
                  if (plan.durationUnit == 'days') {
                    newExpiry = baseDate.add(Duration(days: plan.durationValue));
                  } else {
                    newExpiry = DateTime(baseDate.year, baseDate.month + plan.durationValue, baseDate.day);
                  }
                  
                  final updatedMember = member.copyWith(
                    plan: plan.name,
                    amount: member.amount + payment.amount,
                    expiryDate: newExpiry,
                  );
                  ref.read(membersProvider.notifier).update(updatedMember);
                }
                
                Navigator.pop(ctx);

                // Auto-generate invoice if paid
                if (payment.isPaid) {
                  try {
                    final gymInfo = ref.read(gymInfoProvider);
                    final file = await generateInvoicePDF(member, payment, gymInfo: gymInfo);

                    final invoice = Invoice(
                      id: Uuid().v4(),
                      invoiceNumber: 'INV-${payment.id.substring(0, 8).toUpperCase()}',
                      memberId: member.id,
                      memberName: member.name,
                      amount: payment.amount,
                      date: payment.date,
                      filePath: file.path,
                      paymentId: payment.id,
                    );
                    ref.read(invoiceHistoryProvider.notifier).add(invoice);
                  } catch (e) {
                    debugPrint('Auto-invoice generation failed: $e');
                  }
                }
              },
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

enum _InvoiceMode { download, share, print }

// ── Invoice Action Tile ───────────────────────────────────────────────────────
class _InvoiceAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  const _InvoiceAction({required this.icon, required this.label, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ]),
              ),
              Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Payment Item Card ─────────────────────────────────────────────────────────
class _PaymentItem extends StatelessWidget {
  final Payment payment;
  final VoidCallback onInvoiceTap;
  const _PaymentItem({required this.payment, required this.onInvoiceTap});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    if (payment.isPaid) {
      statusColor = AppColors.success;
      statusIcon = Icons.check_circle;
      statusLabel = 'PAID';
    } else if (payment.isPending) {
      statusColor = AppColors.warning;
      statusIcon = Icons.schedule;
      statusLabel = 'PENDING';
    } else {
      statusColor = AppColors.error;
      statusIcon = Icons.cancel;
      statusLabel = 'FAILED';
    }

    return Padding(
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
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                payment.memberName.isNotEmpty ? payment.memberName[0].toUpperCase() : '?',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(payment.memberName, style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('${payment.description} • ${DateFormat('MMM dd').format(payment.date)}',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${NumberFormat('#,###').format(payment.amount.toInt())}',
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 12, color: statusColor),
                    SizedBox(width: 2),
                    Text(statusLabel,
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: statusColor)),
                  ],
                ),
              ],
            ),
            SizedBox(width: 8),
            // Invoice button
            GestureDetector(
              onTap: onInvoiceTap,
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Icon(Icons.receipt_long, size: 17, color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

