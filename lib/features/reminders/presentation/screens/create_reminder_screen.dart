import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../locations/domain/entities/location_entity.dart';
import '../../../locations/presentation/providers/location_provider.dart';
import '../../domain/entities/reminder_category.dart';
import '../../domain/entities/reminder_entity.dart';
import '../providers/reminder_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/radius_selector.dart';

class CreateReminderScreen extends ConsumerStatefulWidget {
  final ReminderEntity? existing;

  const CreateReminderScreen({super.key, this.existing});

  @override
  ConsumerState<CreateReminderScreen> createState() =>
      _CreateReminderScreenState();
}

class _CreateReminderScreenState extends ConsumerState<CreateReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _messageController = TextEditingController();

  ReminderCategory _category = ReminderCategory.personal;
  LocationEntity? _location;
  double _radius = AppConstants.defaultRadius;
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _titleController.text = existing.title;
      _descController.text = existing.description;
      _messageController.text = existing.notificationMessage;
      _category = existing.category;
      _radius = existing.radiusMeters;
      _enabled = existing.enabled;
      _location = LocationEntity(
        id: existing.id,
        name: existing.locationName,
        address: existing.locationAddress,
        latitude: existing.latitude,
        longitude: existing.longitude,
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final selected = await context.push<LocationEntity>(
      AppRoutes.locationSearch,
    );
    if (selected != null) {
      setState(() => _location = selected);
    }
  }

  Future<void> _pickFromMap() async {
    final selected = await context.push<LocationEntity>(
      AppRoutes.mapPicker,
      extra: _location == null
          ? null
          : {'lat': _location!.latitude, 'lon': _location!.longitude},
    );
    if (selected != null) {
      setState(() => _location = selected);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_location == null) {
      context.showSnack('Please pick a location', isError: true);
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final base = widget.existing;
    final reminder = ReminderEntity(
      id: base?.id ?? '',
      userId: user.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      locationName: _location!.name,
      locationAddress: _location!.address,
      latitude: _location!.latitude,
      longitude: _location!.longitude,
      radiusMeters: _radius,
      notificationMessage: _messageController.text.trim(),
      enabled: _enabled,
      completed: base?.completed ?? false,
      archived: base?.archived ?? false,
      createdAt: base?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      lastTriggeredAt: base?.lastTriggeredAt,
    );

    final saved =
        await ref.read(reminderActionsProvider.notifier).save(reminder);

    if (saved != null && _location != null) {
      await ref
          .read(locationActionsProvider.notifier)
          .saveRecent(_location!);
    }

    if (!mounted) return;
    if (saved != null) {
      context.showSnack(
        widget.existing == null
            ? 'Reminder created'
            : 'Reminder updated',
      );
      context.pop();
    } else {
      final error = ref.read(reminderActionsProvider).error;
      context.showSnack(error?.toString() ?? 'Failed to save reminder',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(reminderActionsProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New reminder' : 'Edit reminder'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Buy milk',
                ),
                validator: Validators.title,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Add notes about this reminder',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Category', style: context.text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final c in ReminderCategory.values)
                    CategoryChip(
                      category: c,
                      selected: _category == c,
                      onTap: () => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Location', style: context.text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              _LocationCard(
                location: _location,
                onSearch: _pickLocation,
                onMap: _pickFromMap,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Radius', style: context.text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              RadiusSelector(
                value: _radius,
                onChanged: (v) => setState(() => _radius = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _messageController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notification message (optional)',
                  hintText:
                      "If empty, we'll use the title in the notification.",
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enabled'),
                subtitle: const Text(
                  'Trigger notification when you enter the area.',
                ),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                onPressed: saving ? null : _submit,
                child: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        widget.existing == null
                            ? 'Create reminder'
                            : 'Save changes',
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final LocationEntity? location;
  final VoidCallback onSearch;
  final VoidCallback onMap;

  const _LocationCard({
    required this.location,
    required this.onSearch,
    required this.onMap,
  });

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
          if (location != null) ...[
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(Icons.place_outlined,
                      color: context.colors.primary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(location!.name, style: context.text.titleMedium),
                      if (location!.address != null)
                        Text(location!.address!,
                            style: context.text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ] else
            Text(
              'No location selected yet.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.6),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('Search'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onMap,
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Map'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
