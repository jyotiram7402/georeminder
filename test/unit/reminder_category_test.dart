import 'package:flutter_test/flutter_test.dart';
import 'package:georeminder/features/reminders/domain/entities/reminder_category.dart';

void main() {
  group('ReminderCategory.fromId', () {
    test('maps known ids correctly', () {
      expect(ReminderCategory.fromId('shopping'), ReminderCategory.shopping);
      expect(ReminderCategory.fromId('grocery'), ReminderCategory.grocery);
      expect(ReminderCategory.fromId('office'), ReminderCategory.office);
    });

    test('falls back to other for unknown ids', () {
      expect(ReminderCategory.fromId('unknown'), ReminderCategory.other);
      expect(ReminderCategory.fromId(''), ReminderCategory.other);
    });
  });
}
