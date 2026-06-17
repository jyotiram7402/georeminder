import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../reminders/domain/entities/reminder_entity.dart';
import '../../../reminders/presentation/providers/reminder_provider.dart';

final searchQueryProvider = StateProvider<String>((_) => '');

final searchResultsProvider = Provider<List<ReminderEntity>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  if (query.isEmpty) return const [];

  final all = ref.watch(remindersStreamProvider).maybeWhen(
        data: (items) => items,
        orElse: () => const <ReminderEntity>[],
      );
  return all.where((r) {
    return r.title.toLowerCase().contains(query) ||
        r.description.toLowerCase().contains(query) ||
        r.locationName.toLowerCase().contains(query) ||
        (r.locationAddress ?? '').toLowerCase().contains(query) ||
        r.category.label.toLowerCase().contains(query);
  }).toList();
});
