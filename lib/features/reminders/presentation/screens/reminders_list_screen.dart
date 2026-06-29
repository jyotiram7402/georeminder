import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../domain/entities/reminder_category.dart';
import '../providers/reminder_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/reminder_card.dart';

class RemindersListScreen extends ConsumerWidget {
  const RemindersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersStreamProvider);
    final filter = ref.watch(categoryFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.reminders),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _openFilterSheet(context, ref),
          ),
        ],
      ),
      body: remindersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(remindersStreamProvider),
        ),
        data: (items) {
          final filtered = items
              .where((r) => !r.archived)
              .where((r) => filter == null || r.category == filter)
              .toList();

          if (filtered.isEmpty) {
            return EmptyState(
              icon: Icons.notifications_none_outlined,
              title: filter == null
                  ? 'No reminders yet'
                  : 'No ${filter.label.toLowerCase()} reminders',
              message: AppStrings.noReminders,
              actionLabel: 'New reminder',
              onAction: () => context.push(AppRoutes.createReminder),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ReminderCategory.values.length + 1,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        final selected = filter == null;
                        return _AllChip(
                          selected: selected,
                          onTap: () =>
                              ref.read(categoryFilterProvider.notifier).state =
                                  null,
                        );
                      }
                      final cat = ReminderCategory.values[i - 1];
                      return CategoryChip(
                        category: cat,
                        selected: filter == cat,
                        onTap: () => ref
                            .read(categoryFilterProvider.notifier)
                            .state = filter == cat ? null : cat,
                      );
                    },
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) {
                    final reminder = filtered[i];
                    return Dismissible(
                      key: ValueKey(reminder.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Delete reminder?'),
                                content: Text(
                                  'Are you sure you want to delete "${reminder.title}"?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            ) ??
                            false;
                      },
                      onDismissed: (_) => ref
                          .read(reminderActionsProvider.notifier)
                          .delete(reminder.id),
                      child: ReminderCard(
                        reminder: reminder,
                        onToggleCompleted: (v) => ref
                            .read(reminderActionsProvider.notifier)
                            .toggleCompleted(reminder.id, v),
                        onTap: () => context.push(
                          AppRoutes.reminderDetail
                              .replaceAll(':id', reminder.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createReminder),
        icon: const Icon(Icons.add),
        label: const Text('New'),
      ),
    );
  }

  void _openFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter by category',
              style: context.text.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _AllChip(
                  selected: ref.watch(categoryFilterProvider) == null,
                  onTap: () {
                    ref.read(categoryFilterProvider.notifier).state = null;
                    Navigator.pop(context);
                  },
                ),
                for (final c in ReminderCategory.values)
                  CategoryChip(
                    category: c,
                    selected: ref.watch(categoryFilterProvider) == c,
                    onTap: () {
                      ref.read(categoryFilterProvider.notifier).state =
                          ref.read(categoryFilterProvider) == c ? null : c;
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _AllChip extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const _AllChip({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color:
                selected ? theme.colorScheme.primary : theme.dividerColor,
          ),
        ),
        child: Text(
          'All',
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
