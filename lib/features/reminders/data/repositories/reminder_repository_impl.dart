import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/network/network_info.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/reminder_local_datasource.dart';
import '../datasources/reminder_remote_datasource.dart';
import '../models/reminder_model.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final ReminderRemoteDataSource _remote;
  final ReminderLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final Uuid _uuid;

  ReminderRepositoryImpl({
    required ReminderRemoteDataSource remote,
    required ReminderLocalDataSource local,
    required NetworkInfo networkInfo,
    Uuid? uuid,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo,
        _uuid = uuid ?? const Uuid();

  @override
  Stream<List<ReminderEntity>> watchReminders(String userId) {
    final controller = StreamController<List<ReminderEntity>>.broadcast();

    final localSub = _local.watch().listen((items) {
      final filtered =
          items.where((r) => r.userId == userId).toList();
      controller.add(filtered);
    });

    StreamSubscription? remoteSub;
    () async {
      final online = await _networkInfo.isConnected;
      if (online) {
        remoteSub = _remote.watch(userId).listen(
          (remoteList) async {
            await _local.putMany(remoteList);
          },
          onError: (_) {},
        );
      }
    }();

    controller.onCancel = () async {
      await localSub.cancel();
      await remoteSub?.cancel();
    };

    return controller.stream;
  }

  @override
  Future<List<ReminderEntity>> getReminders(String userId) async {
    if (await _networkInfo.isConnected) {
      try {
        final remote = await _remote.fetchAll(userId);
        await _local.putMany(remote);
        return remote;
      } catch (_) {}
    }
    return _local.getAll().where((r) => r.userId == userId).toList();
  }

  @override
  Future<ReminderEntity?> getReminder(String id) async {
    final cached = _local.get(id);
    if (cached != null) return cached;
    if (await _networkInfo.isConnected) {
      final remote = await _remote.fetch(id);
      if (remote != null) await _local.put(remote);
      return remote;
    }
    return null;
  }

  @override
  Future<ReminderEntity> save(ReminderEntity reminder) async {
    final now = DateTime.now();
    final entity = reminder.copyWith(
      id: reminder.id.isEmpty ? _uuid.v4() : reminder.id,
      updatedAt: now,
      createdAt:
          reminder.createdAt == DateTime.fromMillisecondsSinceEpoch(0)
              ? now
              : reminder.createdAt,
    );
    final model = ReminderModel.fromEntity(entity);
    await _local.put(model);
    if (await _networkInfo.isConnected) {
      try {
        await _remote.save(model);
      } catch (_) {}
    }
    return model;
  }

  @override
  Future<void> delete(String id) async {
    await _local.remove(id);
    if (await _networkInfo.isConnected) {
      try {
        await _remote.delete(id);
      } catch (_) {}
    }
  }

  @override
  Future<ReminderEntity> setCompleted(String id, bool completed) async {
    return _update(id, (r) => r.copyWith(completed: completed));
  }

  @override
  Future<ReminderEntity> setEnabled(String id, bool enabled) async {
    return _update(id, (r) => r.copyWith(enabled: enabled));
  }

  @override
  Future<ReminderEntity> setArchived(String id, bool archived) async {
    return _update(id, (r) => r.copyWith(archived: archived));
  }

  Future<ReminderEntity> _update(
    String id,
    ReminderEntity Function(ReminderEntity) mutate,
  ) async {
    final existing = _local.get(id);
    if (existing == null) {
      throw StateError('Reminder $id not found');
    }
    final updated = mutate(existing).copyWith(updatedAt: DateTime.now());
    return save(updated);
  }
}
