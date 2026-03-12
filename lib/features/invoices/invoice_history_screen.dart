import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/invoice.dart';

class InvoiceHistoryScreen extends ConsumerStatefulWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  ConsumerState<InvoiceHistoryScreen> createState() => _InvoiceHistoryScreenState();
}

class _InvoiceHistoryScreenState extends ConsumerState<InvoiceHistoryScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final allInvoices = ref.watch(invoiceHistoryProvider);
    final displayedInvoices = allInvoices.where((inv) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return inv.memberName.toLowerCase().contains(q) ||
             inv.invoiceNumber.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice History'),
        backgroundColor: AppColors.backgroundDark,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(16),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search by member name or invoice #',
                  prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.primary.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            
            Expanded(
              child: displayedInvoices.isEmpty
                  ? Center(
                      child: Text('No invoices found',
                          style: TextStyle(color: AppColors.textMuted)),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: displayedInvoices.length,
                      itemBuilder: (context, index) {
                        final inv = displayedInvoices[index];
                        return _InvoiceItemCard(invoice: inv);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceItemCard extends StatelessWidget {
  final Invoice invoice;

  const _InvoiceItemCard({required this.invoice});

  void _showOptions(BuildContext context) {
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
              
              Text('Invoice: ${invoice.invoiceNumber}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              SizedBox(height: 20),
              
              ListTile(
                leading: Icon(Icons.share, color: AppColors.primary),
                title: Text('Share PDF'),
                onTap: () async {
                  Navigator.pop(context);
                  if (File(invoice.filePath).existsSync()) {
                    await Share.shareXFiles([XFile(invoice.filePath)]);
                  }
                },
              ),
              ListTile(
                leading: Icon(Icons.print, color: AppColors.primary),
                title: Text('Print PDF'),
                onTap: () async {
                  Navigator.pop(context);
                  final file = File(invoice.filePath);
                  if (file.existsSync()) {
                    await Printing.layoutPdf(
                      onLayout: (_) async => file.readAsBytes(),
                      name: file.path.split('/').last,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.cardDark,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.picture_as_pdf, color: AppColors.primary),
        ),
        title: Text(invoice.memberName, style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(invoice.invoiceNumber, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            SizedBox(height: 2),
            Text(DateFormat('dd MMM yyyy').format(invoice.date), style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('₹${NumberFormat('#,###').format(invoice.amount.toInt())}',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.success)),
            SizedBox(height: 4),
            Icon(Icons.more_vert, size: 18, color: AppColors.textMuted),
          ],
        ),
        onTap: () => _showOptions(context),
      ),
    );
  }
}

