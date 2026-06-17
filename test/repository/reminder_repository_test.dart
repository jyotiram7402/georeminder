import 'package:flutter_test/flutter_test.dart';
import 'package:georeminder/core/network/network_info.dart';
import 'package:georeminder/features/reminders/data/datasources/reminder_local_datasource.dart';
import 'package:georeminder/features/reminders/data/datasources/reminder_remote_datasource.dart';
import 'package:georeminder/features/reminders/data/models/reminder_model.dart';
import 'package:georeminder/features/reminders/data/repositories/reminder_repository_impl.dart';
import 'package:georeminder/features/reminders/domain/entities/reminder_category.dart';
import 'package:georeminder/features/reminders/domain/entities/reminder_entity.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements ReminderRemoteDataSource {}

class _MockLocal extends Mock implements ReminderLocalDataSource {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

ReminderEntity _entity({String id = '', String userId = 'u1'}) {
  final now = DateTime(2026, 1, 1);
  return ReminderEntity(
    id: id,
    userId: userId,
    title: 'Buy milk',
    description: 'From the dairy aisle',
    category: ReminderCategory.grocery,
    locationName: 'D-Mart',
    latitude: 19.07,
    longitude: 72.87,
    radiusMeters: 500,
    notificationMessage: 'You are near D-Mart',
    enabled: true,
    completed: false,
    archived: false,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late _MockNetworkInfo network;
  late ReminderRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(ReminderModel.fromEntity(_entity(id: 'fallback')));
    registerFallbackValue<Iterable<ReminderModel>>(const <ReminderModel>[]);
  });

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    network = _MockNetworkInfo();
    repository = ReminderRepositoryImpl(
      remote: remote,
      local: local,
      networkInfo: network,
    );
  });

  group('save', () {
    test('writes locally and remotely when online', () async {
      when(() => network.isConnected).thenAnswer((_) async => true);
      when(() => local.put(any())).thenAnswer((_) async {});
      when(() => remote.save(any())).thenAnswer((_) async {});

      final saved = await repository.save(_entity());

      expect(saved.id, isNotEmpty);
      verify(() => local.put(any())).called(1);
      verify(() => remote.save(any())).called(1);
    });

    test('writes only locally when offline', () async {
      when(() => network.isConnected).thenAnswer((_) async => false);
      when(() => local.put(any())).thenAnswer((_) async {});

      await repository.save(_entity());

      verify(() => local.put(any())).called(1);
      verifyNever(() => remote.save(any()));
    });
  });

  group('getReminders', () {
    test('falls back to local cache when offline', () async {
      when(() => network.isConnected).thenAnswer((_) async => false);
      when(() => local.getAll()).thenReturn([
        ReminderModel.fromEntity(_entity(id: 'r1')),
        ReminderModel.fromEntity(_entity(id: 'r2', userId: 'someone-else')),
      ]);

      final result = await repository.getReminders('u1');

      expect(result, hasLength(1));
      expect(result.first.id, 'r1');
      verifyNever(() => remote.fetchAll(any()));
    });

    test('uses remote and caches it when online', () async {
      when(() => network.isConnected).thenAnswer((_) async => true);
      when(() => remote.fetchAll('u1')).thenAnswer(
        (_) async => [ReminderModel.fromEntity(_entity(id: 'remote1'))],
      );
      when(() => local.putMany(any())).thenAnswer((_) async {});

      final result = await repository.getReminders('u1');

      expect(result.first.id, 'remote1');
      verify(() => local.putMany(any())).called(1);
    });
  });

  group('delete', () {
    test('removes from local and remote when online', () async {
      when(() => network.isConnected).thenAnswer((_) async => true);
      when(() => local.remove('r1')).thenAnswer((_) async {});
      when(() => remote.delete('r1')).thenAnswer((_) async {});

      await repository.delete('r1');

      verify(() => local.remove('r1')).called(1);
      verify(() => remote.delete('r1')).called(1);
    });
  });
}
