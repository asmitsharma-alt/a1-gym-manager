import 'package:hive/hive.dart';

class Invoice extends HiveObject {
  String id;
  String invoiceNumber;
  String memberId;
  String memberName;
  double amount;
  DateTime date;
  String filePath;
  String paymentId;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.date,
    required this.filePath,
    required this.paymentId,
  });

  Invoice copyWith({
    String? id,
    String? invoiceNumber,
    String? memberId,
    String? memberName,
    double? amount,
    DateTime? date,
    String? filePath,
    String? paymentId,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      filePath: filePath ?? this.filePath,
      paymentId: paymentId ?? this.paymentId,
    );
  }
}

class InvoiceAdapter extends TypeAdapter<Invoice> {
  @override
  final int typeId = 3;

  @override
  Invoice read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Invoice(
      id: fields[0] as String,
      invoiceNumber: fields[1] as String,
      memberId: fields[2] as String,
      memberName: fields[3] as String,
      amount: fields[4] as double,
      date: fields[5] as DateTime,
      filePath: fields[6] as String,
      paymentId: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Invoice obj) {
    writer.writeByte(8);
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.invoiceNumber);
    writer.writeByte(2); writer.write(obj.memberId);
    writer.writeByte(3); writer.write(obj.memberName);
    writer.writeByte(4); writer.write(obj.amount);
    writer.writeByte(5); writer.write(obj.date);
    writer.writeByte(6); writer.write(obj.filePath);
    writer.writeByte(7); writer.write(obj.paymentId);
  }
}

