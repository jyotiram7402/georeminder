import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';

class RadiusSelector extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const RadiusSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isPreset = AppConstants.radiusPresets.contains(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final preset in AppConstants.radiusPresets)
              _RadiusChip(
                label: preset.formatMeters(),
                selected: value == preset,
                onTap: () => onChanged(preset),
              ),
            _RadiusChip(
              label: isPreset ? 'Custom' : value.formatMeters(),
              selected: !isPreset,
              onTap: () => onChanged(isPreset ? 750 : value),
            ),
          ],
        ),
        if (!isPreset) ...[
          const SizedBox(height: AppSpacing.md),
          Slider(
            value: value.clamp(
              AppConstants.minCustomRadius,
              AppConstants.maxCustomRadius,
            ),
            min: AppConstants.minCustomRadius,
            max: AppConstants.maxCustomRadius,
            divisions: 99,
            label: value.formatMeters(),
            onChanged: onChanged,
          ),
          Text(
            'Custom radius: ${value.formatMeters()}',
            style: context.text.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _RadiusChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadiusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
          label,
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
