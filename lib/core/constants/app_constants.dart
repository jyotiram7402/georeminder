class AppConstants {
  AppConstants._();

  static const String appName = 'GeoReminder';
  static const String appVersion = '1.0.0';

  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  static const String nominatimUserAgent = 'GeoReminderApp/1.0';
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const String defaultCountryCode = 'in';
  static const double defaultLatitude = 20.5937;
  static const double defaultLongitude = 78.9629;
  static const double defaultZoom = 14;

  static const Duration locationStreamInterval = Duration(seconds: 30);
  static const double locationDistanceFilter = 25;
  static const double defaultRadius = 500;

  static const List<double> radiusPresets = [100, 250, 500, 1000];
  static const double minCustomRadius = 50;
  static const double maxCustomRadius = 5000;

  static const String defaultChannelId = 'georeminder_default_channel';
  static const String geofenceChannelId = 'georeminder_geofence_channel';

  static const String userBox = 'user_box';
  static const String remindersBox = 'reminders_box';
  static const String locationsBox = 'locations_box';
  static const String settingsBox = 'settings_box';
  static const String triggeredBox = 'triggered_box';

  static const String themeKey = 'theme_mode';
  static const String notificationsKey = 'notifications_enabled';
  static const String onboardedKey = 'onboarded';

  static const Duration cooldownPerReminder = Duration(hours: 2);
}
