import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/distance_calculator.dart';
import '../../../../services/location_service.dart';
import '../../../reminders/domain/entities/reminder_entity.dart';
import '../../../reminders/presentation/providers/reminder_provider.dart';

class NearbyReminder {
  final ReminderEntity reminder;
  final double distanceMeters;

  const NearbyReminder({required this.reminder, required this.distanceMeters});
}

final nearbyRemindersProvider = Provider<List<NearbyReminder>>((ref) {
  final reminders = ref.watch(activeRemindersProvider);
  final position = ref.watch(positionStreamProvider).maybeWhen(
        data: (p) => p,
        orElse: () => null,
      );
  if (position == null) return const [];

  final mapped = reminders
      .map(
        (r) => NearbyReminder(
          reminder: r,
          distanceMeters: DistanceCalculator.haversine(
            lat1: position.latitude,
            lon1: position.longitude,
            lat2: r.latitude,
            lon2: r.longitude,
          ),
        ),
      )
      .toList()
    ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return mapped.take(5).toList();
});

class DashboardStats {
  final int total;
  final int active;
  final int completed;
  final int withinRange;

  const DashboardStats({
    required this.total,
    required this.active,
    required this.completed,
    required this.withinRange,
  });
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final all = ref.watch(remindersStreamProvider).maybeWhen(
        data: (items) => items,
        orElse: () => const <ReminderEntity>[],
      );
  final nearby = ref.watch(nearbyRemindersProvider);
  return DashboardStats(
    total: all.length,
    active: all.where((r) => r.enabled && !r.completed && !r.archived).length,
    completed: all.where((r) => r.completed).length,
    withinRange:
        nearby.where((n) => n.distanceMeters <= n.reminder.radiusMeters).length,
  );
});
