import '../constants/app_constants.dart';

/// Build-time configuration sourced from `--dart-define` values, with sensible
/// production defaults. Pass overrides at build time, e.g.:
///
/// ```
/// flutter run --dart-define=FLAVOR=staging \
///   --dart-define=NOMINATIM_BASE_URL=https://nominatim.example.org
/// ```
class AppConfig {
  AppConfig._();

  static const String flavor =
      String.fromEnvironment('FLAVOR', defaultValue: 'production');

  static const String nominatimBaseUrl = String.fromEnvironment(
    'NOMINATIM_BASE_URL',
    defaultValue: AppConstants.nominatimBaseUrl,
  );

  static const String nominatimUserAgent = String.fromEnvironment(
    'NOMINATIM_USER_AGENT',
    defaultValue: AppConstants.nominatimUserAgent,
  );

  static const String countryCode = String.fromEnvironment(
    'SEARCH_COUNTRY_CODE',
    defaultValue: AppConstants.defaultCountryCode,
  );

  static bool get isProduction => flavor == 'production';
}
