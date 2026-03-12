import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../data/models/member.dart';
import '../../data/models/payment.dart';

// ── Gym Defaults ──────────────────────────────────────────────────────────────
class _Gym {
  static String name    = 'A1 Premium Gym';
  static String address = 'Main Branch, City Center';
  static String phone   = '+91 98765 43210';
  static String email   = 'a1gym@example.com';
  static String gst     = 'GST: 27AABCA1234Z1Z5';
  static String terms   =
      'All payments are non-refundable. Membership is non-transferable. '
      'The gym reserves the right to update plans with prior notice.';
}

// ── Palette ───────────────────────────────────────────────────────────────────
const _gold  = PdfColor(0.788, 0.663, 0.290);   // #C9A94A
const _dark  = PdfColor(0.059, 0.055, 0.035);   // #0F0E09
const _card  = PdfColor(0.109, 0.102, 0.063);   // #1C1A10
const _grey  = PdfColor(0.533, 0.533, 0.463);   // #888876
const _white = PdfColors.white;
const _green = PdfColor(0.298, 0.686, 0.314);   // #4CAF50
const _red   = PdfColor(1.000, 0.267, 0.267);   // #FF4444

// ═════════════════════════════════════════════════════════════════════════════
/// Generate a professional A1 Gym invoice PDF.
/// Returns the saved [File] ready for share / print / download.
// ═════════════════════════════════════════════════════════════════════════════
Future<File> generateInvoicePDF(
  Member member,
  Payment payment, {
  Map<String, String>? gymInfo,
}) async {
  final gymName    = gymInfo?['name']     ?? _Gym.name;
  final gymAddress = gymInfo?['location'] ?? _Gym.address;
  final gymPhone   = gymInfo?['contact']  ?? _Gym.phone;
  final gymEmail   = gymInfo?['email']    ?? _Gym.email;
  final gymGst     = gymInfo?['gst']      ?? _Gym.gst;

  final invoiceNumber = 'INV-${payment.id.substring(0, 8).toUpperCase()}';
  final invoiceDate   = DateFormat('dd MMM yyyy').format(payment.date);
  final joinDate      = DateFormat('dd MMM yyyy').format(member.joinDate);
  final expiryDate    = DateFormat('dd MMM yyyy').format(member.expiryDate);

  String duration = 'Monthly';
  final planLower = member.plan.toLowerCase();
  if (planLower.contains('annual') || planLower.contains('yearly')) {
    duration = 'Yearly';
  } else if (planLower.contains('quarterly')) {
    duration = 'Quarterly';
  } else if (planLower.contains('weekly')) {
    duration = 'Weekly';
  }

  final taxRate = 0.0;
  final subtotal = payment.amount;
  final tax      = subtotal * taxRate;
  final total    = subtotal + tax;
  final money    = NumberFormat('#,##,###.00', 'en_IN');
  final short    = NumberFormat('#,##,###', 'en_IN');

  final statusColor = payment.isPaid ? _green : (payment.isPending ? _gold : _red);
  final statusLabel = payment.status.toUpperCase();

  // ── Fonts ─────────────────────────────────────────────────────────────────
  final fontReg    = await PdfGoogleFonts.robotoRegular();
  final fontBold   = await PdfGoogleFonts.robotoBold();
  final fontItalic = await PdfGoogleFonts.robotoItalic();

  // ── Style helpers ─────────────────────────────────────────────────────────
  pw.TextStyle ts({pw.Font? font, double size = 9, PdfColor color = _white}) =>
    pw.TextStyle(font: font ?? fontReg, fontSize: size, color: color);

  pw.Widget divider({PdfColor color = _gold, double v = 8}) => pw.Container(
    margin: pw.EdgeInsets.symmetric(vertical: v),
    height: 1, color: color,
  );

  pw.Widget thinLine() => pw.Container(
    margin: pw.EdgeInsets.symmetric(vertical: 5),
    height: 0.5, color: _grey,
  );

  pw.Widget sectionTag(String text) => pw.Row(children: [
    pw.Container(width: 3, height: 14, color: _gold),
    pw.SizedBox(width: 6),
    pw.Text(text, style: ts(font: fontBold, size: 11)),
  ]);

  pw.Widget kvRow(String k, String v, {bool bold = false, bool accent = false}) =>
    pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 2.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(k, style: ts(size: 8.5, color: _grey)),
          pw.Flexible(
            child: pw.Text(v,
              textAlign: pw.TextAlign.right,
              style: ts(font: bold ? fontBold : fontReg, size: 8.5, color: accent ? _gold : _white)),
          ),
        ],
      ),
    );

  pw.Widget card({required pw.Widget child}) => pw.Container(
    padding: pw.EdgeInsets.all(12),
    decoration: pw.BoxDecoration(
      color: _card,
      borderRadius: pw.BorderRadius.circular(6),
      border: pw.Border.all(color: _gold, width: 0.5),
    ),
    child: child,
  );

  pw.Widget labelChip(String text) => pw.Text(text,
    style: ts(font: fontBold, size: 7, color: _gold));

  pw.TableRow tableHeader(List<String> cols) => pw.TableRow(
    decoration: pw.BoxDecoration(color: _gold),
    children: cols.map((c) => pw.Padding(
      padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: pw.Text(c, style: ts(font: fontBold, size: 8.5, color: _dark)),
    )).toList(),
  );

  pw.TableRow tableRow(List<String> cells) => pw.TableRow(
    decoration: pw.BoxDecoration(color: _card),
    children: cells.map((c) => pw.Padding(
      padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      child: pw.Text(c, style: ts(size: 8.5)),
    )).toList(),
  );

  // ── Build page ────────────────────────────────────────────────────────────
  final pdf = pw.Document(
    title: 'A1 Gym Invoice – ${member.name}',
    author: gymName,
    creator: 'A1 Gym Manager',
  );

  pdf.addPage(pw.Page(
    pageFormat: PdfPageFormat.a4,
    margin: pw.EdgeInsets.zero,
    build: (ctx) => pw.Container(
      color: _dark,
      padding: pw.EdgeInsets.symmetric(horizontal: 36, vertical: 28),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [

          // ── HEADER ──────────────────────────────────────────────────────
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Logo + gym info
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(children: [
                    pw.Container(
                      width: 44, height: 44,
                      decoration: pw.BoxDecoration(
                        color: _gold,
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      alignment: pw.Alignment.center,
                      child: pw.Text('A1', style: ts(font: fontBold, size: 20, color: _dark)),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(gymName, style: ts(font: fontBold, size: 17, color: _gold)),
                        pw.Text('Premium Fitness & Wellness',
                          style: ts(font: fontItalic, size: 8, color: _grey)),
                      ],
                    ),
                  ]),
                  pw.SizedBox(height: 8),
                  pw.Text(gymAddress, style: ts(size: 8, color: _grey)),
                  pw.Text(gymPhone,   style: ts(size: 8, color: _grey)),
                  if (gymEmail.isNotEmpty) pw.Text(gymEmail, style: ts(size: 8, color: _grey)),
                  if (gymGst.isNotEmpty)   pw.Text(gymGst,   style: ts(size: 8, color: _grey)),
                ],
              ),
              pw.Spacer(),
              // Invoice meta
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('PAYMENT INVOICE',
                    style: ts(font: fontBold, size: 20, color: _white)),
                  pw.SizedBox(height: 6),
                  pw.Container(
                    padding: pw.EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: pw.BoxDecoration(
                      color: statusColor,
                      borderRadius: pw.BorderRadius.circular(20),
                    ),
                    child: pw.Text(statusLabel,
                      style: ts(font: fontBold, size: 8.5, color: _dark)),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text('Invoice : $invoiceNumber',
                    style: ts(font: fontBold, size: 9.5, color: _gold)),
                  pw.Text('Date    : $invoiceDate', style: ts(size: 8.5, color: _grey)),
                  pw.Text('Method  : Cash / UPI',  style: ts(size: 8.5, color: _grey)),
                ],
              ),
            ],
          ),

          divider(),

          // ── DETAILS TWO-COLUMN ───────────────────────────────────────────
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Customer
              pw.Expanded(child: card(child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  sectionTag('Customer Details'),
                  thinLine(),
                  kvRow('Member Name', member.name, bold: true),
                  kvRow('Phone',       member.phone),
                  if (member.address.isNotEmpty) kvRow('Address', member.address),
                  kvRow('Plan',        member.plan, bold: true, accent: true),
                  kvRow('Member ID',   '#${member.id.substring(0, 8).toUpperCase()}'),
                ],
              ))),
              pw.SizedBox(width: 10),
              // Membership
              pw.Expanded(child: card(child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  sectionTag('Membership Details'),
                  thinLine(),
                  kvRow('Duration',        duration),
                  kvRow('Join Date',       joinDate),
                  kvRow('Expiry Date',     expiryDate, bold: true),
                  kvRow('Status',          member.isActive ? 'ACTIVE' : 'EXPIRED',
                    bold: true, accent: member.isActive),
                  kvRow('Days Remaining',
                    member.isActive ? '${member.daysUntilExpiry} days' : 'Expired'),
                ],
              ))),
            ],
          ),

          pw.SizedBox(height: 14),

          // ── PAYMENT TABLE ────────────────────────────────────────────────
          sectionTag('Payment Details'),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(color: _gold, width: 0.5),
            columnWidths: {
              0: pw.FlexColumnWidth(3),
              1: pw.FlexColumnWidth(2),
              2: pw.FlexColumnWidth(2.5),
              3: pw.FlexColumnWidth(1.8),
            },
            children: [
              tableHeader(['Description', 'Duration', 'Period', 'Amount']),
              tableRow([
                '${member.plan} Membership',
                duration,
                '$joinDate → $expiryDate',
                '₹${short.format(payment.amount.toInt())}',
              ]),
            ],
          ),

          pw.SizedBox(height: 14),

          // ── SUMMARY ──────────────────────────────────────────────────────
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.SizedBox(
                width: 230,
                child: card(child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    labelChip('SUMMARY'),
                    pw.SizedBox(height: 6),
                    kvRow('Subtotal', '₹${money.format(subtotal)}'),
                    kvRow('Tax (${(taxRate * 100).toInt()}%)',
                      taxRate == 0 ? 'Nil' : '₹${money.format(tax)}'),
                    thinLine(),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('TOTAL PAID',
                          style: ts(font: fontBold, size: 11, color: _gold)),
                        pw.Text('₹${money.format(total)}',
                          style: ts(font: fontBold, size: 13, color: _gold)),
                      ],
                    ),
                  ],
                )),
              ),
            ],
          ),

          pw.Spacer(),
          divider(v: 4),

          // ── FOOTER ───────────────────────────────────────────────────────
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Thank you for choosing $gymName! 💪',
                    style: ts(font: fontBold, size: 10, color: _gold)),
                  pw.SizedBox(height: 4),
                  pw.Text('We are committed to your fitness journey.',
                    style: ts(size: 8, color: _grey)),
                  pw.SizedBox(height: 6),
                  pw.Text('Terms & Conditions',
                    style: ts(font: fontBold, size: 8, color: _grey)),
                  pw.SizedBox(height: 2),
                  pw.Text(_Gym.terms,
                    style: pw.TextStyle(font: fontItalic, fontSize: 7, color: _grey),
                    maxLines: 3),
                ],
              )),
              pw.SizedBox(width: 20),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(gymName, style: ts(font: fontBold, size: 10, color: _gold)),
                  pw.Text(gymPhone,   style: ts(size: 8, color: _grey)),
                  if (gymEmail.isNotEmpty) pw.Text(gymEmail, style: ts(size: 8, color: _grey)),
                  pw.SizedBox(height: 6),
                  pw.Text(invoiceNumber,
                    style: ts(font: fontBold, size: 7.5, color: _grey)),
                  pw.Text('Generated: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
                    style: ts(size: 7, color: _grey)),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  ));

  // ── Save to file ──────────────────────────────────────────────────────────
  final bytes    = await pdf.save();
  final dir      = await getApplicationDocumentsDirectory();
  final safeName = member.name.trim().replaceAll(RegExp(r'\s+'), '_');
  final datePart = DateFormat('yyyy_MM_dd').format(payment.date);
  final fileName = 'invoice_${safeName}_$datePart.pdf';
  final file     = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes);
  return file;
}

