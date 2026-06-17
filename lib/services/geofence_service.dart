import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/distance_calculator.dart';
import 'hive_service.dart';
import 'location_service.dart';
import 'notification_service.dart';

class GeofenceService {
  GeofenceService._();
  static final GeofenceService instance = GeofenceService._();

  StreamSubscription<Position>? _positionSub;
  bool _started = false;

  Future<void> init() async {}

  Future<void> start() async {
    if (_started) return;
    _started = true;

    final enabled = await LocationService.instance.isServiceEnabled();
    if (!enabled) return;

    final permission = await LocationService.instance.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    _positionSub = LocationService.instance
        .watchPosition(
          distanceFilter: AppConstants.locationDistanceFilter.toInt(),
        )
        .listen(_onPosition, onError: (_) {});
  }

  Future<void> stop() async {
    await _positionSub?.cancel();
    _positionSub = null;
    _started = false;
  }

  Future<void> restart() async {
    await stop();
    await start();
  }

  Future<void> _onPosition(Position position) async {
    final reminders = HiveService.instance.reminders.values
        .where((r) => r.enabled && !r.completed && !r.archived)
        .toList();
    if (reminders.isEmpty) return;

    final triggered = HiveService.instance.triggered;
    final now = DateTime.now();

    for (final r in reminders) {
      final distance = DistanceCalculator.haversine(
        lat1: position.latitude,
        lon1: position.longitude,
        lat2: r.latitude,
        lon2: r.longitude,
      );

      if (distance > r.radiusMeters) continue;

      final lastTriggered = triggered.get(r.id);
      if (lastTriggered is int) {
        final last = DateTime.fromMillisecondsSinceEpoch(lastTriggered);
        if (now.difference(last) < AppConstants.cooldownPerReminder) continue;
      }

      await NotificationService.instance.showGeofenceNotification(
        id: r.id.hashCode,
        locationName: r.locationName,
        task: r.notificationMessage.isNotEmpty
            ? r.notificationMessage
            : r.title,
      );

      await triggered.put(r.id, now.millisecondsSinceEpoch);
    }
  }
}

final geofenceServiceProvider =
    Provider<GeofenceService>((ref) => GeofenceService.instance);
