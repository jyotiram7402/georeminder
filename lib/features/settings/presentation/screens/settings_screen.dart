import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../services/location_service.dart';
import '../../../../services/notification_service.dart';
import '../../../../shared/providers/settings_provider.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  LocationPermission? _permission;
  bool _serviceEnabled = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final permission = await LocationService.instance.checkPermission();
    final enabled = await LocationService.instance.isServiceEnabled();
    if (!mounted) return;
    setState(() {
      _permission = permission;
      _serviceEnabled = enabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _SectionTitle(text: 'Appearance'),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Theme'),
            subtitle: Text(_themeLabel(themeMode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemeSheet(themeMode),
          ),
          const Divider(height: 1),
          _SectionTitle(text: 'Notifications'),
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Enable notifications'),
            subtitle: const Text('Receive alerts when near saved places'),
            value: settings.notificationsEnabled,
            onChanged: (v) async {
              await ref
                  .read(settingsProvider.notifier)
                  .setNotificationsEnabled(v);
              if (v) {
                await NotificationService.instance.requestPermissions();
              }
            },
          ),
          const Divider(height: 1),
          _SectionTitle(text: 'Location'),
          ListTile(
            leading: const Icon(Icons.my_location_outlined),
            title: const Text('Location services'),
            subtitle: Text(_serviceEnabled ? 'Enabled' : 'Disabled'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await LocationService.instance.openLocationSettings();
              _refresh();
            },
          ),
          ListTile(
            leading: const Icon(Icons.gps_fixed_outlined),
            title: const Text('Permission status'),
            subtitle: Text(_permissionLabel(_permission)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await LocationService.instance.requestPermission();
              await LocationService.instance.requestBackgroundPermission();
              _refresh();
            },
          ),
          ListTile(
            leading: const Icon(Icons.battery_saver_outlined),
            title: const Text('Battery optimization'),
            subtitle: const Text(
                'Disable battery optimization for reliable background geofencing.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showBatteryGuide(),
          ),
          const Divider(height: 1),
          _SectionTitle(text: 'About'),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showPrivacyPolicy,
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About GeoReminder'),
            subtitle: const Text('Version 1.0.0'),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authActionsProvider.notifier).signOut();
                if (context.mounted) {
                  context.go(AppRoutes.login);
                }
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
            ),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.dark => 'Dark',
        ThemeMode.light => 'Light',
        ThemeMode.system => 'System default',
      };

  String _permissionLabel(LocationPermission? permission) {
    switch (permission) {
      case LocationPermission.always:
        return 'Always allowed (recommended)';
      case LocationPermission.whileInUse:
        return 'Allowed while using the app';
      case LocationPermission.denied:
        return 'Denied';
      case LocationPermission.deniedForever:
        return 'Denied forever - enable from system settings';
      case LocationPermission.unableToDetermine:
      case null:
        return 'Unknown';
    }
  }

  void _showThemeSheet(ThemeMode current) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mode in ThemeMode.values)
              RadioListTile<ThemeMode>(
                value: mode,
                groupValue: current,
                title: Text(_themeLabel(mode)),
                onChanged: (value) {
                  if (value != null) {
                    ref.read(themeModeProvider.notifier).setMode(value);
                  }
                  Navigator.pop(context);
                },
              ),
          ],
        );
      },
    );
  }

  void _showBatteryGuide() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Battery optimization', style: context.text.titleLarge),
            const SizedBox(height: AppSpacing.md),
            const Text(
              '1. Open your phone Settings.\n'
              '2. Go to Apps -> GeoReminder.\n'
              '3. Tap Battery -> Allow background activity.\n'
              '4. Set battery usage to Unrestricted.\n\n'
              'This is required so GeoReminder can monitor your location for '
              'geofence triggers even when the screen is off.',
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () async {
                await LocationService.instance.openAppSettings();
                if (mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.settings),
              label: const Text('Open app settings'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Privacy policy'),
        content: const SingleChildScrollView(
          child: Text(
            'GeoReminder uses your location only to trigger reminders you create. '
            'Your reminders are stored in Firebase Cloud Firestore tied to your account, '
            'and a local copy is stored on this device using Hive for offline use. '
            'No location data is shared with third parties. You can delete your account '
            'and data by contacting support.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Text(
        text.toUpperCase(),
        style: context.text.labelSmall?.copyWith(
          letterSpacing: 1.2,
          color: context.colors.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
