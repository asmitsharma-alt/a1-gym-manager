import 'package:hive/hive.dart';

class Payment extends HiveObject {
  String id;
  String memberId;
  String memberName;
  double amount;
  DateTime date;
  String description;
  String status; // paid, pending, failed

  Payment({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.date,
    required this.description,
    this.status = 'paid',
  });

  bool get isPaid => status == 'paid';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';

  Payment copyWith({
    String? id,
    String? memberId,
    String? memberName,
    double? amount,
    DateTime? date,
    String? description,
    String? status,
  }) {
    return Payment(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }
}

class PaymentAdapter extends TypeAdapter<Payment> {
  @override
  final int typeId = 2;

  @override
  Payment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Payment(
      id: fields[0] as String,
      memberId: fields[1] as String,
      memberName: fields[2] as String,
      amount: fields[3] as double,
      date: fields[4] as DateTime,
      description: fields[5] as String,
      status: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Payment obj) {
    writer.writeByte(7);
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.memberId);
    writer.writeByte(2); writer.write(obj.memberName);
    writer.writeByte(3); writer.write(obj.amount);
    writer.writeByte(4); writer.write(obj.date);
    writer.writeByte(5); writer.write(obj.description);
    writer.writeByte(6); writer.write(obj.status);
  }
}

