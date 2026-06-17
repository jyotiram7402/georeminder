import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final String id;
  final String name;
  final String? address;
  final double latitude;
  final double longitude;
  final DateTime? savedAt;

  const LocationEntity({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.savedAt,
  });

  LocationEntity copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    DateTime? savedAt,
  }) {
    return LocationEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  @override
  List<Object?> get props => [id, name, address, latitude, longitude, savedAt];
}
