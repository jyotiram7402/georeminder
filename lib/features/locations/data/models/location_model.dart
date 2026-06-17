import 'package:hive/hive.dart';

import '../../domain/entities/location_entity.dart';

class LocationModel extends LocationEntity {
  const LocationModel({
    required super.id,
    required super.name,
    required super.latitude,
    required super.longitude,
    super.address,
    super.savedAt,
  });

  factory LocationModel.fromEntity(LocationEntity e) {
    return LocationModel(
      id: e.id,
      name: e.name,
      address: e.address,
      latitude: e.latitude,
      longitude: e.longitude,
      savedAt: e.savedAt,
    );
  }
}

class LocationModelAdapter extends TypeAdapter<LocationModel> {
  @override
  final int typeId = 2;

  @override
  LocationModel read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final count = reader.readByte();
    for (var i = 0; i < count; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }
    return LocationModel(
      id: fields[0] as String,
      name: fields[1] as String,
      address: fields[2] as String?,
      latitude: fields[3] as double,
      longitude: fields[4] as double,
      savedAt: fields[5] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(fields[5] as int),
    );
  }

  @override
  void write(BinaryWriter writer, LocationModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.latitude)
      ..writeByte(4)
      ..write(obj.longitude)
      ..writeByte(5)
      ..write(obj.savedAt?.millisecondsSinceEpoch);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationModelAdapter && runtimeType == other.runtimeType;
}
