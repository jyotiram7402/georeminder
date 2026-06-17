import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_info.dart';
import '../../../../services/firebase_service.dart';
import '../../../../services/geofence_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/reminder_local_datasource.dart';
import '../../data/datasources/reminder_remote_datasource.dart';
import '../../data/repositories/reminder_repository_impl.dart';
import '../../domain/entities/reminder_category.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';

final reminderRemoteDataSourceProvider =
    Provider<ReminderRemoteDataSource>((ref) {
  return ReminderRemoteDataSource(ref.watch(firestoreProvider));
});

final reminderLocalDataSourceProvider =
    Provider<ReminderLocalDataSource>((ref) => ReminderLocalDataSource());

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepositoryImpl(
    remote: ref.watch(reminderRemoteDataSourceProvider),
    local: ref.watch(reminderLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final remindersStreamProvider =
    StreamProvider.autoDispose<List<ReminderEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(reminderRepositoryProvider).watchReminders(user.id);
});

final activeRemindersProvider = Provider.autoDispose<List<ReminderEntity>>((ref) {
  return ref.watch(remindersStreamProvider).maybeWhen(
        data: (items) => items
            .where((r) => !r.archived && !r.completed)
            .toList(),
        orElse: () => const [],
      );
});

final completedRemindersProvider =
    Provider.autoDispose<List<ReminderEntity>>((ref) {
  return ref.watch(remindersStreamProvider).maybeWhen(
        data: (items) => items
            .where((r) => r.completed && !r.archived)
            .toList(),
        orElse: () => const [],
      );
});

final reminderByIdProvider =
    Provider.autoDispose.family<ReminderEntity?, String>((ref, id) {
  return ref.watch(remindersStreamProvider).maybeWhen(
        data: (items) {
          for (final r in items) {
            if (r.id == id) return r;
          }
          return null;
        },
        orElse: () => null,
      );
});

final categoryFilterProvider = StateProvider<ReminderCategory?>((_) => null);

final filteredActiveRemindersProvider =
    Provider.autoDispose<List<ReminderEntity>>((ref) {
  final active = ref.watch(activeRemindersProvider);
  final filter = ref.watch(categoryFilterProvider);
  if (filter == null) return active;
  return active.where((r) => r.category == filter).toList();
});

class ReminderActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final ReminderRepository _repository;
  final GeofenceService _geofence;

  ReminderActionsNotifier(this._repository, this._geofence)
      : super(const AsyncValue.data(null));

  Future<ReminderEntity?> save(ReminderEntity reminder) async {
    state = const AsyncValue.loading();
    try {
      final saved = await _repository.save(reminder);
      state = const AsyncValue.data(null);
      await _geofence.restart();
      return saved;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<bool> delete(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.delete(id);
      state = const AsyncValue.data(null);
      await _geofence.restart();
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> toggleCompleted(String id, bool value) async {
    await _repository.setCompleted(id, value);
    await _geofence.restart();
  }

  Future<void> toggleEnabled(String id, bool value) async {
    await _repository.setEnabled(id, value);
    await _geofence.restart();
  }

  Future<void> toggleArchived(String id, bool value) async {
    await _repository.setArchived(id, value);
    await _geofence.restart();
  }
}

final reminderActionsProvider = StateNotifierProvider<ReminderActionsNotifier,
    AsyncValue<void>>((ref) {
  return ReminderActionsNotifier(
    ref.watch(reminderRepositoryProvider),
    ref.watch(geofenceServiceProvider),
  );
});
