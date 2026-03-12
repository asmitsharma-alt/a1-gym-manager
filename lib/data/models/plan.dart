import 'package:hive/hive.dart';

class Plan extends HiveObject {
  String id;
  String name;
  int durationValue; // e.g., 1, 3, 12
  String durationUnit; // 'months' or 'days'
  double amount;
  String description;
  List<String> features;
  bool isPopular;

  Plan({
    required this.id,
    required this.name,
    required this.durationValue,
    required this.durationUnit,
    required this.amount,
    this.description = '',
    required this.features,
    this.isPopular = false,
  });

  String get durationLabel {
    final unit = durationUnit == 'months' ? 'Month' : 'Day';
    final s = durationValue == 1 ? '' : 's';
    return '$durationValue $unit$s';
  }

  int get durationInDays {
    if (durationUnit == 'days') return durationValue;
    return durationValue * 30; // Approximation for sorting if needed
  }

  Plan copyWith({
    String? id,
    String? name,
    int? durationValue,
    String? durationUnit,
    double? amount,
    String? description,
    List<String>? features,
    bool? isPopular,
  }) {
    return Plan(
      id: id ?? this.id,
      name: name ?? this.name,
      durationValue: durationValue ?? this.durationValue,
      durationUnit: durationUnit ?? this.durationUnit,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      features: features ?? this.features,
      isPopular: isPopular ?? this.isPopular,
    );
  }
}

class PlanAdapter extends TypeAdapter<Plan> {
  @override
  final int typeId = 1;

  @override
  Plan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Plan(
      id: fields[0] as String,
      name: fields[1] as String,
      durationValue: fields[2] as int,
      durationUnit: fields[3] as String,
      amount: fields[4] as double,
      description: fields[5] as String,
      features: (fields[6] as List).cast<String>(),
      isPopular: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Plan obj) {
    writer.writeByte(8);
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.name);
    writer.writeByte(2); writer.write(obj.durationValue);
    writer.writeByte(3); writer.write(obj.durationUnit);
    writer.writeByte(4); writer.write(obj.amount);
    writer.writeByte(5); writer.write(obj.description);
    writer.writeByte(6); writer.write(obj.features);
    writer.writeByte(7); writer.write(obj.isPopular);
  }
}

