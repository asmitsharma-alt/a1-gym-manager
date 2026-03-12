import 'package:hive/hive.dart';
import '../models/payment.dart';

class PaymentRepository {
  static String boxName = 'payments';

  Box<Payment> get _box => Hive.box<Payment>(boxName);

  List<Payment> getAll() {
    final list = _box.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<Payment> getByMemberId(String memberId) {
    final list = _box.values.where((p) => p.memberId == memberId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> add(Payment payment) async {
    await _box.put(payment.id, payment);
  }

  Future<void> update(Payment payment) async {
    await _box.put(payment.id, payment);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clear() async {
    await _box.clear();
  }

  Future<void> addAll(List<Payment> items) async {
    final map = {for (var i in items) i.id: i};
    await _box.putAll(map);
  }

  double getTotalRevenue() {
    return _box.values.where((p) => p.isPaid).fold(0.0, (sum, p) => sum + p.amount);
  }

  double getMonthlyRevenue(int year, int month) {
    return _box.values
        .where((p) => p.isPaid && p.date.year == year && p.date.month == month)
        .fold(0.0, (sum, p) => sum + p.amount);
  }

  List<Payment> getByMonth(int year, int month) {
    final list = _box.values
        .where((p) => p.date.year == year && p.date.month == month)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }
}

