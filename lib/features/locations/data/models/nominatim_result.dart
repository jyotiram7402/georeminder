import '../../domain/entities/location_entity.dart';

class NominatimResult {
  final String placeId;
  final String displayName;
  final String? name;
  final double latitude;
  final double longitude;
  final String? type;
  final Map<String, dynamic>? address;

  const NominatimResult({
    required this.placeId,
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.name,
    this.type,
    this.address,
  });

  factory NominatimResult.fromJson(Map<String, dynamic> json) {
    return NominatimResult(
      placeId: json['place_id']?.toString() ?? '',
      displayName: (json['display_name'] as String?) ?? '',
      name: json['name'] as String?,
      latitude: double.tryParse(json['lat']?.toString() ?? '') ?? 0,
      longitude: double.tryParse(json['lon']?.toString() ?? '') ?? 0,
      type: json['type'] as String?,
      address: json['address'] is Map<String, dynamic>
          ? json['address'] as Map<String, dynamic>
          : null,
    );
  }

  String get shortName {
    if (name != null && name!.isNotEmpty) return name!;
    final addr = address;
    if (addr != null) {
      for (final key in [
        'amenity',
        'shop',
        'building',
        'tourism',
        'leisure',
        'village',
        'town',
        'suburb',
        'city',
        'county',
      ]) {
        final v = addr[key];
        if (v is String && v.isNotEmpty) return v;
      }
    }
    final first = displayName.split(',').first.trim();
    return first.isEmpty ? displayName : first;
  }

  LocationEntity toEntity() {
    return LocationEntity(
      id: placeId,
      name: shortName,
      address: displayName,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
