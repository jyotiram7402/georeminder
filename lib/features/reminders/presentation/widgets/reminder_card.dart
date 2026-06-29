import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/reminder_entity.dart';

class ReminderCard extends StatelessWidget {
  final ReminderEntity reminder;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggleCompleted;
  final double? distanceMeters;

  const ReminderCard({
    super.key,
    required this.reminder,
    this.onTap,
    this.onToggleCompleted,
    this.distanceMeters,
  });

  @override
  Widget build(BuildContext context) {
    final category = reminder.category;
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(category.icon, color: category.color, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reminder.title,
                            style: context.text.titleMedium?.copyWith(
                              decoration: reminder.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: reminder.completed
                                  ? context.colors.onSurface.withValues(alpha: 0.45)
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!reminder.enabled)
                          Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.sm),
                            child: Icon(
                              Icons.notifications_off_outlined,
                              size: 16,
                              color: context.colors.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: context.colors.onSurface.withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            reminder.locationName,
                            style: context.text.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (distanceMeters != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${distanceMeters!.formatMeters()} away',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Updated ${DateFormatter.relative(reminder.updatedAt)}',
                      style: context.text.labelSmall,
                    ),
                  ],
                ),
              ),
              if (onToggleCompleted != null)
                Checkbox(
                  value: reminder.completed,
                  shape: const CircleBorder(),
                  onChanged: (v) => onToggleCompleted?.call(v ?? false),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
