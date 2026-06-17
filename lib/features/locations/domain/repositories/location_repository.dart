import '../entities/location_entity.dart';
import '../../data/models/nominatim_result.dart';

abstract class LocationRepository {
  Future<List<NominatimResult>> search(String query);
  Future<NominatimResult?> reverse(double lat, double lon);
  List<LocationEntity> recentLocations();
  Future<void> saveRecent(LocationEntity location);
  Future<void> clearRecent();
}
