import 'package:hive/hive.dart';
import '../models/member.dart';

class MemberRepository {
  static String boxName = 'members';

  Box<Member> get _box => Hive.box<Member>(boxName);

  List<Member> getAll() => _box.values.toList();

  Member? getById(String id) {
    try {
      return _box.values.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> add(Member member) async {
    await _box.put(member.id, member);
  }

  Future<void> update(Member member) async {
    await _box.put(member.id, member);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clear() async {
    await _box.clear();
  }

  Future<void> addAll(List<Member> items) async {
    final map = {for (var i in items) i.id: i};
    await _box.putAll(map);
  }

  List<Member> getActive() => _box.values.where((m) => m.isActive).toList();

  List<Member> getExpired() => _box.values.where((m) => !m.isActive).toList();

  List<Member> getExpiringSoon() => _box.values.where((m) => m.isExpiringSoon).toList();

  List<Member> search(String query) {
    final q = query.toLowerCase();
    return _box.values.where((m) =>
      m.name.toLowerCase().contains(q) ||
      m.phone.toLowerCase().contains(q)
    ).toList();
  }
}

