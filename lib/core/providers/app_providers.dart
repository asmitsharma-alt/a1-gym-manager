import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/theme_manager.dart';
import '../../data/models/member.dart';
import '../../data/models/plan.dart';
import '../../data/models/payment.dart';
import '../../data/models/invoice.dart';
import '../../data/repositories/member_repository.dart';
import '../../data/repositories/plan_repository.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/repositories/invoice_repository.dart';

// Repositories
final memberRepositoryProvider = Provider((ref) => MemberRepository());
final planRepositoryProvider = Provider((ref) => PlanRepository());
final paymentRepositoryProvider = Provider((ref) => PaymentRepository());
final invoiceRepositoryProvider = Provider((ref) => InvoiceRepository());

// Members
final membersProvider = StateNotifierProvider<MembersNotifier, List<Member>>((ref) {
  return MembersNotifier(ref.watch(memberRepositoryProvider));
});

class MembersNotifier extends StateNotifier<List<Member>> {
  final MemberRepository _repo;
  MembersNotifier(this._repo) : super([]) { refresh(); }

  void refresh() { state = _repo.getAll(); }

  Future<void> add(Member member) async {
    await _repo.add(member);
    refresh();
  }

  Future<void> update(Member member) async {
    await _repo.update(member);
    refresh();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    refresh();
  }
}

// member search
final memberSearchQueryProvider = StateProvider<String>((ref) => '');
final memberFilterProvider = StateProvider<String>((ref) => 'all');

final filteredMembersProvider = Provider<List<Member>>((ref) {
  final members = ref.watch(membersProvider);
  final query = ref.watch(memberSearchQueryProvider);
  final filter = ref.watch(memberFilterProvider);

  var result = members;

  if (query.isNotEmpty) {
    final q = query.toLowerCase();
    result = result.where((m) =>
      m.name.toLowerCase().contains(q) ||
      m.phone.toLowerCase().contains(q)
    ).toList();
  }

  switch (filter) {
    case 'active':
      result = result.where((m) => m.isActive).toList();
      break;
    case 'expired':
      result = result.where((m) => !m.isActive).toList();
      break;
  }

  return result;
});

// Plans
final plansProvider = StateNotifierProvider<PlansNotifier, List<Plan>>((ref) {
  return PlansNotifier(ref.watch(planRepositoryProvider));
});

class PlansNotifier extends StateNotifier<List<Plan>> {
  final PlanRepository _repo;
  PlansNotifier(this._repo) : super([]) { refresh(); }

  void refresh() { state = _repo.getAll(); }

  Future<void> add(Plan plan) async {
    await _repo.add(plan);
    refresh();
  }

  Future<void> update(Plan plan) async {
    await _repo.update(plan);
    refresh();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    refresh();
  }
}

// Payments
final paymentsProvider = StateNotifierProvider<PaymentsNotifier, List<Payment>>((ref) {
  return PaymentsNotifier(ref.watch(paymentRepositoryProvider));
});

class PaymentsNotifier extends StateNotifier<List<Payment>> {
  final PaymentRepository _repo;
  PaymentsNotifier(this._repo) : super([]) { refresh(); }

  void refresh() { state = _repo.getAll(); }

  Future<void> add(Payment payment) async {
    await _repo.add(payment);
    refresh();
  }

  Future<void> update(Payment payment) async {
    await _repo.update(payment);
    refresh();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    refresh();
  }
}

// Invoices
final invoiceHistoryProvider = StateNotifierProvider<InvoiceHistoryNotifier, List<Invoice>>((ref) {
  return InvoiceHistoryNotifier(ref.watch(invoiceRepositoryProvider));
});

class InvoiceHistoryNotifier extends StateNotifier<List<Invoice>> {
  final InvoiceRepository _repo;
  InvoiceHistoryNotifier(this._repo) : super([]) { refresh(); }

  void refresh() { state = _repo.getAll(); }

  Future<void> add(Invoice invoice) async {
    await _repo.add(invoice);
    refresh();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    refresh();
  }
}

// Gym Info
final gymInfoProvider = StateNotifierProvider<GymInfoNotifier, Map<String, String>>((ref) {
  return GymInfoNotifier();
});

class GymInfoNotifier extends StateNotifier<Map<String, String>> {
  GymInfoNotifier()
      : super({
          'name': 'A1 Premium Gym',
          'location': 'Main Branch',
          'contact': '+91 98765 43210',
          'email': 'contact@a1gym.com',
          'gst': 'GST: 27AABCA1234Z1Z5',
        });

  void update(Map<String, String> info) => state = {...state, ...info};
}

// Dashboard stats
final totalMembersProvider = Provider<int>((ref) => ref.watch(membersProvider).length);
final activeMembersProvider = Provider<int>((ref) => ref.watch(membersProvider).where((m) => m.isActive).length);
final expiringMembersProvider = Provider<List<Member>>((ref) => ref.watch(membersProvider).where((m) => m.isExpiringSoon).toList());

// Categorized Expiry
final expiringIn3DaysProvider = Provider<List<Member>>((ref) {
  final now = DateTime.now();
  final target = DateTime(now.year, now.month, now.day).add(const Duration(days: 3));
  return ref.watch(membersProvider).where((m) {
    if (!m.isActive) return false;
    final exp = DateTime(m.expiryDate.year, m.expiryDate.month, m.expiryDate.day);
    return exp.isAfter(DateTime(now.year, now.month, now.day)) && !exp.isAfter(target);
  }).toList();
});

final expiringTodayProvider = Provider<List<Member>>((ref) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return ref.watch(membersProvider).where((m) {
    if (!m.isActive) return false;
    final exp = DateTime(m.expiryDate.year, m.expiryDate.month, m.expiryDate.day);
    return exp.isAtSameMomentAs(today);
  }).toList();
});

final alreadyExpiredProvider = Provider<List<Member>>((ref) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return ref.watch(membersProvider).where((m) {
     final exp = DateTime(m.expiryDate.year, m.expiryDate.month, m.expiryDate.day);
     return exp.isBefore(today);
  }).toList();
});

final totalRevenueProvider = Provider<double>((ref) {
  return ref.watch(paymentsProvider).where((p) => p.isPaid).fold(0.0, (sum, p) => sum + p.amount);
});
final monthlyRevenueProvider = Provider<double>((ref) {
  final now = DateTime.now();
  return ref.watch(paymentsProvider)
      .where((p) => p.isPaid && p.date.year == now.year && p.date.month == now.month)
      .fold(0.0, (sum, p) => sum + p.amount);
});

// Navigation
final currentTabProvider = StateProvider<int>((ref) => 0);

// Theme
final themeProvider = StateNotifierProvider<ThemeNotifier, AppTheme>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<AppTheme> {
  final _box = Hive.box('settings');
  ThemeNotifier() : super(AppTheme.darkPremium) {
    final saved = _box.get('theme') as String?;
    if (saved != null) {
      state = ThemeManager.fromString(saved);
      ThemeManager.setTheme(state);
    } else {
      ThemeManager.setTheme(state);
    }
  }

  void setTheme(AppTheme theme) {
    state = theme;
    ThemeManager.setTheme(theme);
    _box.put('theme', theme.name);
  }
}

