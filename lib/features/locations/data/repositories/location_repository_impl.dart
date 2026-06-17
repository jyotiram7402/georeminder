import 'package:uuid/uuid.dart';

import '../../../../services/hive_service.dart';
import '../../../../services/nominatim_service.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../models/location_model.dart';
import '../models/nominatim_result.dart';

class LocationRepositoryImpl implements LocationRepository {
  final NominatimService _nominatim;
  final Uuid _uuid;

  LocationRepositoryImpl(this._nominatim, [Uuid? uuid])
      : _uuid = uuid ?? const Uuid();

  @override
  Future<List<NominatimResult>> search(String query) =>
      _nominatim.search(query);

  @override
  Future<NominatimResult?> reverse(double lat, double lon) =>
      _nominatim.reverse(lat: lat, lon: lon);

  @override
  List<LocationEntity> recentLocations() {
    final items = HiveService.instance.locations.values.toList()
      ..sort(
        (a, b) =>
            (b.savedAt ?? DateTime(0)).compareTo(a.savedAt ?? DateTime(0)),
      );
    return items.take(20).toList();
  }

  @override
  Future<void> saveRecent(LocationEntity location) async {
    final box = HiveService.instance.locations;
    final id = location.id.isEmpty ? _uuid.v4() : location.id;
    final entry = LocationModel.fromEntity(
      location.copyWith(id: id, savedAt: DateTime.now()),
    );
    await box.put(id, entry);

    if (box.length > 30) {
      final sorted = box.values.toList()
        ..sort(
          (a, b) =>
              (a.savedAt ?? DateTime(0)).compareTo(b.savedAt ?? DateTime(0)),
        );
      for (final old in sorted.take(box.length - 30)) {
        await box.delete(old.id);
      }
    }
  }

  @override
  Future<void> clearRecent() => HiveService.instance.locations.clear();
}
