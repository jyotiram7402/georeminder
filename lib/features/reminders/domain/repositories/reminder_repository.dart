import '../entities/reminder_entity.dart';

abstract class ReminderRepository {
  Stream<List<ReminderEntity>> watchReminders(String userId);
  Future<List<ReminderEntity>> getReminders(String userId);
  Future<ReminderEntity?> getReminder(String id);
  Future<ReminderEntity> save(ReminderEntity reminder);
  Future<void> delete(String id);
  Future<ReminderEntity> setCompleted(String id, bool completed);
  Future<ReminderEntity> setEnabled(String id, bool enabled);
  Future<ReminderEntity> setArchived(String id, bool archived);
}
