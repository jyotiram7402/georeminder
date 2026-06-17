import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

import '../../domain/entities/reminder_category.dart';
import '../../domain/entities/reminder_entity.dart';

class ReminderModel extends ReminderEntity {
  const ReminderModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.description,
    required super.category,
    required super.locationName,
    required super.latitude,
    required super.longitude,
    required super.radiusMeters,
    required super.notificationMessage,
    required super.enabled,
    required super.completed,
    required super.archived,
    required super.createdAt,
    required super.updatedAt,
    super.locationAddress,
    super.lastTriggeredAt,
  });

  factory ReminderModel.fromEntity(ReminderEntity e) {
    return ReminderModel(
      id: e.id,
      userId: e.userId,
      title: e.title,
      description: e.description,
      category: e.category,
      locationName: e.locationName,
      locationAddress: e.locationAddress,
      latitude: e.latitude,
      longitude: e.longitude,
      radiusMeters: e.radiusMeters,
      notificationMessage: e.notificationMessage,
      enabled: e.enabled,
      completed: e.completed,
      archived: e.archived,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
      lastTriggeredAt: e.lastTriggeredAt,
    );
  }

  factory ReminderModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    DateTime parseDt(dynamic v) {
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    DateTime? parseDtOrNull(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    return ReminderModel(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      category: ReminderCategory.fromId(
        (data['category'] as String?) ?? 'other',
      ),
      locationName: (data['locationName'] as String?) ?? '',
      locationAddress: data['locationAddress'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      radiusMeters: (data['radiusMeters'] as num?)?.toDouble() ?? 500,
      notificationMessage: (data['notificationMessage'] as String?) ?? '',
      enabled: (data['enabled'] as bool?) ?? true,
      completed: (data['completed'] as bool?) ?? false,
      archived: (data['archived'] as bool?) ?? false,
      createdAt: parseDt(data['createdAt']),
      updatedAt: parseDt(data['updatedAt']),
      lastTriggeredAt: parseDtOrNull(data['lastTriggeredAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'category': category.id,
      'locationName': locationName,
      'locationAddress': locationAddress,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'notificationMessage': notificationMessage,
      'enabled': enabled,
      'completed': completed,
      'archived': archived,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lastTriggeredAt':
          lastTriggeredAt == null ? null : Timestamp.fromDate(lastTriggeredAt!),
    };
  }
}

class ReminderModelAdapter extends TypeAdapter<ReminderModel> {
  @override
  final int typeId = 1;

  @override
  ReminderModel read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final count = reader.readByte();
    for (var i = 0; i < count; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }
    return ReminderModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      title: fields[2] as String,
      description: fields[3] as String,
      category: ReminderCategory.fromId(fields[4] as String),
      locationName: fields[5] as String,
      locationAddress: fields[6] as String?,
      latitude: fields[7] as double,
      longitude: fields[8] as double,
      radiusMeters: fields[9] as double,
      notificationMessage: fields[10] as String,
      enabled: fields[11] as bool,
      completed: fields[12] as bool,
      archived: fields[13] as bool,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[14] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[15] as int),
      lastTriggeredAt: fields[16] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(fields[16] as int),
    );
  }

  @override
  void write(BinaryWriter writer, ReminderModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.category.id)
      ..writeByte(5)
      ..write(obj.locationName)
      ..writeByte(6)
      ..write(obj.locationAddress)
      ..writeByte(7)
      ..write(obj.latitude)
      ..writeByte(8)
      ..write(obj.longitude)
      ..writeByte(9)
      ..write(obj.radiusMeters)
      ..writeByte(10)
      ..write(obj.notificationMessage)
      ..writeByte(11)
      ..write(obj.enabled)
      ..writeByte(12)
      ..write(obj.completed)
      ..writeByte(13)
      ..write(obj.archived)
      ..writeByte(14)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(15)
      ..write(obj.updatedAt.millisecondsSinceEpoch)
      ..writeByte(16)
      ..write(obj.lastTriggeredAt?.millisecondsSinceEpoch);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderModelAdapter && runtimeType == other.runtimeType;
}
