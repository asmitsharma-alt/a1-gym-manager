import 'package:hive_flutter/hive_flutter.dart';
import '../models/invoice.dart';

class InvoiceRepository {
  final Box<Invoice> _box = Hive.box<Invoice>('invoices');

  List<Invoice> getAll() {
    return _box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> add(Invoice invoice) async {
    await _box.put(invoice.id, invoice);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> update(Invoice invoice) async {
    await invoice.save();
  }
}

