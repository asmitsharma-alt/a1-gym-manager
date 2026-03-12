import 'package:hive/hive.dart';

class Member extends HiveObject {
  String id;
  String name;
  String phone;
  String address;
  String plan;
  double amount;
  DateTime joinDate;
  DateTime expiryDate;
  String notes;
  String? photoPath;

  Member({
    required this.id,
    required this.name,
    required this.phone,
    this.address = '',
    required this.plan,
    required this.amount,
    required this.joinDate,
    required this.expiryDate,
    this.notes = '',
    this.photoPath,
  });

  bool get isActive => expiryDate.isAfter(DateTime.now());

  bool get isExpiringSoon {
    final now = DateTime.now();
    final diff = expiryDate.difference(now).inDays;
    return diff >= 0 && diff <= 7;
  }

  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  Member copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    String? plan,
    double? amount,
    DateTime? joinDate,
    DateTime? expiryDate,
    String? notes,
    String? photoPath,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      plan: plan ?? this.plan,
      amount: amount ?? this.amount,
      joinDate: joinDate ?? this.joinDate,
      expiryDate: expiryDate ?? this.expiryDate,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}

class MemberAdapter extends TypeAdapter<Member> {
  @override
  final int typeId = 0;

  @override
  Member read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Member(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String,
      address: fields[3] as String,
      plan: fields[4] as String,
      amount: fields[5] as double,
      joinDate: fields[6] as DateTime,
      expiryDate: fields[7] as DateTime,
      notes: fields[8] as String,
      photoPath: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Member obj) {
    writer.writeByte(10);
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.name);
    writer.writeByte(2); writer.write(obj.phone);
    writer.writeByte(3); writer.write(obj.address);
    writer.writeByte(4); writer.write(obj.plan);
    writer.writeByte(5); writer.write(obj.amount);
    writer.writeByte(6); writer.write(obj.joinDate);
    writer.writeByte(7); writer.write(obj.expiryDate);
    writer.writeByte(8); writer.write(obj.notes);
    writer.writeByte(9); writer.write(obj.photoPath);
  }
}

