import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../domain/entities/location_entity.dart';
import '../providers/location_provider.dart';
import '../widgets/location_search_result.dart';

class LocationSearchScreen extends ConsumerStatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  ConsumerState<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  void _onChanged() {
    _debounce?.cancel();
    final value = _controller.text;
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(locationSearchProvider.notifier).search(value);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  void _pickFromMap() {
    context.push(AppRoutes.mapPicker).then((value) {
      if (value is LocationEntity && mounted) {
        Navigator.of(context).pop(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(locationSearchProvider);
    final recent = ref.watch(recentLocationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.searchLocation),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search city, place or shop',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _controller.clear();
                            ref.read(locationSearchProvider.notifier).clear();
                            setState(() {});
                          },
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
              ),
              child: OutlinedButton.icon(
                onPressed: _pickFromMap,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Pick from map instead'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _buildBody(results, recent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    AsyncValue results,
    List<LocationEntity> recent,
  ) {
    if (_controller.text.isEmpty) {
      if (recent.isEmpty) {
        return const EmptyState(
          icon: Icons.history,
          title: 'No recent locations',
          message:
              'Search for any place or shop in India. Recent locations will appear here.',
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: recent.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Text(
                AppStrings.recentLocations.toUpperCase(),
                style: context.text.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                  color: context.colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            );
          }
          final loc = recent[i - 1];
          return LocationResultTile(
            icon: Icons.history,
            title: loc.name,
            subtitle: loc.address,
            onTap: () => Navigator.of(context).pop(loc),
          );
        },
      );
    }

    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: e.toString(),
        onRetry: () =>
            ref.read(locationSearchProvider.notifier).search(_controller.text),
      ),
      data: (list) {
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.search_off,
            title: 'No results',
            message: 'Try a different keyword or pick from map.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final result = list[i];
            return LocationResultTile(
              title: result.shortName,
              subtitle: result.displayName,
              onTap: () {
                final entity = result.toEntity();
                ref
                    .read(locationActionsProvider.notifier)
                    .saveRecent(entity);
                Navigator.of(context).pop(entity);
              },
            );
          },
        );
      },
    );
  }
}
