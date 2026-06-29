import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/extensions.dart';
import '../providers/reminder_provider.dart';

class ReminderDetailScreen extends ConsumerWidget {
  final String reminderId;

  const ReminderDetailScreen({super.key, required this.reminderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminder = ref.watch(reminderByIdProvider(reminderId));
    if (reminder == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Reminder not found')),
      );
    }

    final actions = ref.read(reminderActionsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(
              AppRoutes.createReminder,
              extra: reminder,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete reminder?'),
                  content: Text(
                    'Are you sure you want to delete "${reminder.title}"?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await actions.delete(reminder.id);
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: reminder.category.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: reminder.category.color,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(reminder.category.icon,
                      color: Colors.white, size: 26),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reminder.title, style: context.text.headlineSmall),
                      const SizedBox(height: 2),
                      Text(reminder.category.label,
                          style: context.text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (reminder.description.isNotEmpty) ...[
            _Section(
              title: 'Description',
              child: Text(reminder.description, style: context.text.bodyMedium),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _Section(
            title: 'Location',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reminder.locationName, style: context.text.titleMedium),
                if (reminder.locationAddress != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      reminder.locationAddress!,
                      style: context.text.bodySmall,
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: SizedBox(
                    height: 200,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(
                          reminder.latitude,
                          reminder.longitude,
                        ),
                        initialZoom: 15,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.none,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: AppConstants.osmTileUrl,
                          userAgentPackageName: 'com.jyotiram.georeminder',
                        ),
                        CircleLayer(
                          circles: [
                            CircleMarker(
                              point: LatLng(
                                reminder.latitude,
                                reminder.longitude,
                              ),
                              color: context.colors.primary.withValues(alpha: 0.15),
                              borderColor:
                                  context.colors.primary.withValues(alpha: 0.6),
                              borderStrokeWidth: 1.5,
                              useRadiusInMeter: true,
                              radius: reminder.radiusMeters,
                            ),
                          ],
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(
                                reminder.latitude,
                                reminder.longitude,
                              ),
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.location_on,
                                color: context.colors.primary,
                                size: 32,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Radius: ${reminder.radiusMeters.formatMeters()}',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _Section(
            title: 'Notification',
            child: Text(
              reminder.notificationMessage.isNotEmpty
                  ? reminder.notificationMessage
                  : 'You are near ${reminder.locationName}. ${reminder.title}',
              style: context.text.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _Section(
            title: 'Status',
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enabled'),
                  subtitle: const Text('Notify when you enter the radius'),
                  value: reminder.enabled,
                  onChanged: (v) => actions.toggleEnabled(reminder.id, v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Completed'),
                  subtitle: const Text('Marks this task as done'),
                  value: reminder.completed,
                  onChanged: (v) => actions.toggleCompleted(reminder.id, v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Archived'),
                  subtitle: const Text('Hide from active reminders'),
                  value: reminder.archived,
                  onChanged: (v) => actions.toggleArchived(reminder.id, v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Created ${DateFormatter.dateTime(reminder.createdAt)}',
            style: context.text.labelSmall,
          ),
          Text(
            'Updated ${DateFormatter.dateTime(reminder.updatedAt)}',
            style: context.text.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
