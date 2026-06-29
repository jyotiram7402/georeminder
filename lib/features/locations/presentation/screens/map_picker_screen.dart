import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../services/location_service.dart';
import '../../domain/entities/location_entity.dart';
import '../providers/location_provider.dart';

class MapPickerScreen extends ConsumerStatefulWidget {
  final double? initialLat;
  final double? initialLon;

  const MapPickerScreen({super.key, this.initialLat, this.initialLon});

  @override
  ConsumerState<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends ConsumerState<MapPickerScreen> {
  final MapController _mapController = MapController();
  late LatLng _center;
  bool _resolving = false;
  String _label = 'Pin location';
  String? _address;

  @override
  void initState() {
    super.initState();
    _center = LatLng(
      widget.initialLat ?? AppConstants.defaultLatitude,
      widget.initialLon ?? AppConstants.defaultLongitude,
    );
    _resolve();
    if (widget.initialLat == null) _useCurrent();
  }

  Future<void> _useCurrent() async {
    try {
      final pos = await LocationService.instance.getCurrentPosition();
      final point = LatLng(pos.latitude, pos.longitude);
      _mapController.move(point, AppConstants.defaultZoom);
      setState(() => _center = point);
      _resolve();
    } catch (_) {}
  }

  Future<void> _resolve() async {
    setState(() => _resolving = true);
    try {
      final repo = ref.read(locationRepositoryProvider);
      final result = await repo.reverse(_center.latitude, _center.longitude);
      if (!mounted) return;
      setState(() {
        _label = result?.shortName ?? 'Pin location';
        _address = result?.displayName;
        _resolving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _resolving = false);
    }
  }

  void _confirm() {
    final entity = LocationEntity(
      id: '${_center.latitude},${_center.longitude}',
      name: _label,
      address: _address,
      latitude: _center.latitude,
      longitude: _center.longitude,
    );
    ref.read(locationActionsProvider.notifier).saveRecent(entity);
    Navigator.of(context).pop(entity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick on map'),
        actions: [
          IconButton(
            tooltip: 'My location',
            icon: const Icon(Icons.my_location_rounded),
            onPressed: _useCurrent,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: AppConstants.defaultZoom,
              onPositionChanged: (camera, _) {
                _center = camera.center;
              },
              onMapEvent: (event) {
                if (event is MapEventMoveEnd) _resolve();
              },
            ),
            children: [
              TileLayer(
                urlTemplate: AppConstants.osmTileUrl,
                userAgentPackageName: 'com.jyotiram.georeminder',
                maxZoom: 19,
              ),
            ],
          ),
          IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 44,
                    color: context.colors.primary,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: Theme.of(context).dividerColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _label,
                            style: context.text.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_resolving)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 1.5),
                          ),
                      ],
                    ),
                    if (_address != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _address!,
                        style: context.text.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton.icon(
                      onPressed: _confirm,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Use this location'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
