# Environment configuration

GeoReminder keeps configuration **compile-time and explicit**. There is no runtime `.env` parsing dependency — values are injected with Flutter's built-in `--dart-define` mechanism and read through `lib/core/config/app_config.dart`. This is the recommended, dependency-free approach for Flutter and keeps secrets out of the bundle string table.

## What lives where

| Concern                     | Location                                              | How to set                                  |
| --------------------------- | ----------------------------------------------------- | ------------------------------------------- |
| Firebase keys / app ids     | `lib/firebase_options.dart`                           | `flutterfire configure`                     |
| Android Google Services     | `android/app/google-services.json`                    | Download from Firebase console (git-ignored)|
| Flavor & Nominatim settings | `lib/core/config/app_config.dart`                     | `--dart-define` at build time               |
| Tunable app constants       | `lib/core/constants/app_constants.dart`               | Edit in code                                |

## Available `--dart-define` keys

See [`.env.example`](../.env.example) for the canonical list:

- `FLAVOR` — `production` (default) / `staging` / `development`
- `NOMINATIM_BASE_URL` — geocoding endpoint
- `NOMINATIM_USER_AGENT` — identifies the app per Nominatim usage policy
- `SEARCH_COUNTRY_CODE` — ISO country code scoping search (default `in`)

## Usage

```bash
flutter run \
  --dart-define=FLAVOR=staging \
  --dart-define=SEARCH_COUNTRY_CODE=in
```

For repeatable builds, store these in a JSON file and pass `--dart-define-from-file`:

`config/production.json`
```json
{
  "FLAVOR": "production",
  "NOMINATIM_BASE_URL": "https://nominatim.openstreetmap.org",
  "NOMINATIM_USER_AGENT": "GeoReminderApp/1.0",
  "SEARCH_COUNTRY_CODE": "in"
}
```

```bash
flutter build apk --release --dart-define-from-file=config/production.json
```

## Defaults

If you build with no defines, the production defaults in `AppConfig` apply, so the app works out of the box once Firebase is configured.

## Secrets policy

- Never commit `google-services.json`, keystores, or `key.properties` (all git-ignored).
- The Nominatim public endpoint requires no key. If you self-host or use a keyed mirror, pass its URL via `NOMINATIM_BASE_URL` and keep any key out of source control.
