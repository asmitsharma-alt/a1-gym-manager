import 'package:hive/hive.dart';
import '../models/plan.dart';

class PlanRepository {
  static String boxName = 'plans_v2';

  Box<Plan> get _box => Hive.box<Plan>(boxName);

  List<Plan> getAll() => _box.values.toList();

  Plan? getById(String id) {
    try {
      return _box.values.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> add(Plan plan) async {
    await _box.put(plan.id, plan);
  }

  Future<void> update(Plan plan) async {
    await _box.put(plan.id, plan);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clear() async {
    await _box.clear();
  }

  Future<void> addAll(List<Plan> items) async {
    final map = {for (var i in items) i.id: i};
    await _box.putAll(map);
  }

  Future<void> seedDefaults() async {
    if (_box.isNotEmpty) return;
    final defaults = [
      Plan(id: 'plan_monthly', name: 'Monthly Plan', durationValue: 1, durationUnit: 'months', amount: 1500, description: 'Standard monthly access', features: [
        'Access to all gym equipment', 'Locker room access', '1 Guest pass per month',
      ]),
      Plan(id: 'plan_quarterly', name: 'Quarterly Plan', durationValue: 3, durationUnit: 'months', amount: 4000, description: 'Best value for 3 months', isPopular: true, features: [
        'All Monthly features', '2 Personal training sessions', 'Sauna & Spa access', 'Towel service included',
      ]),
      Plan(id: 'plan_yearly', name: 'Yearly Plan', durationValue: 12, durationUnit: 'months', amount: 12000, description: 'Full year commitment', features: [
        'Full VIP Access', 'Unlimited Personal Training', 'Nutrition Consultation', 'Free Gym Apparel kit',
      ]),
    ];
    for (final p in defaults) {
      await _box.put(p.id, p);
    }
  }
}

