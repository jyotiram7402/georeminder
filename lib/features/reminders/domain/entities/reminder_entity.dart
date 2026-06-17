import 'package:equatable/equatable.dart';

import 'reminder_category.dart';

class ReminderEntity extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String description;
  final ReminderCategory category;
  final String locationName;
  final String? locationAddress;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final String notificationMessage;
  final bool enabled;
  final bool completed;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastTriggeredAt;

  const ReminderEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.notificationMessage,
    required this.enabled,
    required this.completed,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
    this.locationAddress,
    this.lastTriggeredAt,
  });

  ReminderEntity copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    ReminderCategory? category,
    String? locationName,
    String? locationAddress,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    String? notificationMessage,
    bool? enabled,
    bool? completed,
    bool? archived,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastTriggeredAt,
  }) {
    return ReminderEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      locationName: locationName ?? this.locationName,
      locationAddress: locationAddress ?? this.locationAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      notificationMessage: notificationMessage ?? this.notificationMessage,
      enabled: enabled ?? this.enabled,
      completed: completed ?? this.completed,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastTriggeredAt: lastTriggeredAt ?? this.lastTriggeredAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        description,
        category,
        locationName,
        locationAddress,
        latitude,
        longitude,
        radiusMeters,
        notificationMessage,
        enabled,
        completed,
        archived,
        createdAt,
        updatedAt,
        lastTriggeredAt,
      ];
}
