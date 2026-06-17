import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/nominatim_service.dart';
import '../../data/models/nominatim_result.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepositoryImpl(ref.watch(nominatimServiceProvider));
});

final recentLocationsProvider = Provider<List<LocationEntity>>((ref) {
  return ref.watch(locationRepositoryProvider).recentLocations();
});

class LocationSearchNotifier
    extends StateNotifier<AsyncValue<List<NominatimResult>>> {
  final LocationRepository _repository;

  LocationSearchNotifier(this._repository)
      : super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final results = await _repository.search(query);
      state = AsyncValue.data(results);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() {
    state = const AsyncValue.data([]);
  }
}

final locationSearchProvider = StateNotifierProvider<LocationSearchNotifier,
    AsyncValue<List<NominatimResult>>>((ref) {
  return LocationSearchNotifier(ref.watch(locationRepositoryProvider));
});

class LocationActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final LocationRepository _repository;

  LocationActionsNotifier(this._repository)
      : super(const AsyncValue.data(null));

  Future<void> saveRecent(LocationEntity location) async {
    await _repository.saveRecent(location);
  }

  Future<void> clearRecent() async {
    await _repository.clearRecent();
  }
}

final locationActionsProvider = StateNotifierProvider<LocationActionsNotifier,
    AsyncValue<void>>((ref) {
  return LocationActionsNotifier(ref.watch(locationRepositoryProvider));
});

final reverseGeocodeProvider =
    FutureProvider.family<NominatimResult?, ({double lat, double lon})>(
        (ref, args) async {
  return ref
      .watch(locationRepositoryProvider)
      .reverse(args.lat, args.lon);
});
