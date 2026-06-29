import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../locations/presentation/providers/location_provider.dart';
import '../../../reminders/presentation/providers/reminder_provider.dart';
import '../../../reminders/presentation/widgets/reminder_card.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/quick_actions.dart';
import '../widgets/stats_grid.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final nearby = ref.watch(nearbyRemindersProvider);
    final upcoming = ref.watch(activeRemindersProvider).take(5).toList();
    final recentLocations = ref.watch(recentLocationsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(remindersStreamProvider);
            await Future<void>.delayed(const Duration(milliseconds: 600));
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: context.text.bodySmall,
                        ),
                        Text(
                          user?.displayName ?? AppConstants.appName,
                          style: context.text.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push(AppRoutes.settings),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              StatsGrid(stats: stats),
              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(
                title: AppStrings.quickActions,
              ),
              const SizedBox(height: AppSpacing.md),
              const QuickActions(),
              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(
                title: AppStrings.nearbyReminders,
                subtitle: nearby.isEmpty
                    ? 'No reminders are nearby right now.'
                    : 'Closest first',
              ),
              const SizedBox(height: AppSpacing.md),
              if (nearby.isEmpty)
                _emptyTile(context, 'Nothing near you',
                    'Create a reminder and watch this list update.')
              else
                Column(
                  children: [
                    for (final n in nearby) ...[
                      ReminderCard(
                        reminder: n.reminder,
                        distanceMeters: n.distanceMeters,
                        onTap: () => context.push(
                          AppRoutes.reminderDetail
                              .replaceAll(':id', n.reminder.id),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(
                title: AppStrings.upcomingReminders,
                actionLabel: 'See all',
                onAction: () => context.go(AppRoutes.reminders),
              ),
              const SizedBox(height: AppSpacing.md),
              if (upcoming.isEmpty)
                _emptyTile(context, AppStrings.noReminders, '')
              else
                Column(
                  children: [
                    for (final r in upcoming) ...[
                      ReminderCard(
                        reminder: r,
                        onTap: () => context.push(
                          AppRoutes.reminderDetail.replaceAll(':id', r.id),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              if (recentLocations.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                _SectionHeader(title: AppStrings.recentLocations),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recentLocations.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, i) {
                      final loc = recentLocations[i];
                      return Container(
                        width: 160,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.place_outlined,
                                color: context.colors.primary, size: 18),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              loc.name,
                              style: context.text.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (loc.address != null)
                              Text(
                                loc.address!,
                                style: context.text.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyTile(BuildContext context, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(Icons.inbox_outlined,
              color: context.colors.onSurface.withValues(alpha: 0.5)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.bodyMedium),
                if (subtitle.isNotEmpty)
                  Text(subtitle, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleMedium),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(subtitle!, style: context.text.bodySmall),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}
