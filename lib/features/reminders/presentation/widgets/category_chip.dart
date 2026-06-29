import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/reminder_category.dart';

class CategoryChip extends StatelessWidget {
  final ReminderCategory category;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  const CategoryChip({
    super.key,
    required this.category,
    this.selected = false,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    final theme = Theme.of(context);
    final padding = compact
        ? const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.xs)
        : const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: padding,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: selected ? color : theme.dividerColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.icon, size: compact ? 14 : 16, color: color),
            SizedBox(width: compact ? AppSpacing.xs : AppSpacing.sm),
            Text(
              category.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected ? color : theme.colorScheme.onSurface,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
