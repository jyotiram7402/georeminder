import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../core/errors/exceptions.dart';

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  Future<LocationPermission> requestPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<bool> requestBackgroundPermission() async {
    final status = await ph.Permission.locationAlways.request();
    return status.isGranted;
  }

  Future<Position> getCurrentPosition() async {
    final enabled = await isServiceEnabled();
    if (!enabled) {
      throw const LocationException('Location services are disabled');
    }
    final permission = await requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const PermissionException('Location permission denied');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Stream<Position> watchPosition({
    int distanceFilter = 25,
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      ),
    );
  }

  Future<void> openAppSettings() => ph.openAppSettings();
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

final locationServiceProvider =
    Provider<LocationService>((ref) => LocationService.instance);

final currentPositionProvider = FutureProvider<Position?>((ref) async {
  try {
    return await LocationService.instance.getCurrentPosition();
  } catch (_) {
    return null;
  }
});

final positionStreamProvider = StreamProvider<Position>((ref) {
  return LocationService.instance.watchPosition();
});
