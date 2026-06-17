import 'package:hive/hive.dart';

import '../../../../services/hive_service.dart';
import '../models/reminder_model.dart';

class ReminderLocalDataSource {
  Box<ReminderModel> get _box => HiveService.instance.reminders;

  List<ReminderModel> getAll() => _box.values.toList();

  Stream<List<ReminderModel>> watch() async* {
    yield getAll();
    yield* _box
        .watch()
        .map((_) => getAll());
  }

  ReminderModel? get(String id) => _box.get(id);

  Future<void> put(ReminderModel reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<void> putMany(Iterable<ReminderModel> reminders) async {
    await _box.putAll({for (final r in reminders) r.id: r});
  }

  Future<void> remove(String id) async => _box.delete(id);

  Future<void> clear() => _box.clear();
}
