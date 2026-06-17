# Android setup, permissions & notifications

This guide covers the Android-specific configuration: permissions, location, background monitoring, and notifications.

## 1. Prerequisites

- Flutter (latest stable, >= 3.22)
- Android Studio with an Android SDK (API 34) and a device or emulator running **API 23+**
- `google-services.json` in `android/app/` (see [FIREBASE_SETUP.md](FIREBASE_SETUP.md))

## 2. Gradle configuration (already wired in this repo)

- `android/settings.gradle` declares the Android, Kotlin, and Google Services plugins.
- `android/app/build.gradle`:
  - `applicationId` / `namespace`: `com.southco.georeminder`
  - `minSdk 23`, `targetSdk 34`, `compileSdk 34`
  - `multiDexEnabled true`
  - Core-library desugaring enabled (required by `flutter_local_notifications`)
  - Firebase BoM dependencies
- `android/app/proguard-rules.pro` keeps Firebase, Geolocator, local notifications, and Hive classes for release builds.

If you change the package name, update it in **all** of: `build.gradle` (`applicationId` + `namespace`), `AndroidManifest.xml`, the Kotlin `MainActivity` package, and the Firebase console app registration.

## 3. Permissions

`android/app/src/main/AndroidManifest.xml` declares:

| Permission                            | Why                                                        |
| ------------------------------------- | ---------------------------------------------------------- |
| `INTERNET`, `ACCESS_NETWORK_STATE`    | Firestore sync + Nominatim search                          |
| `ACCESS_FINE_LOCATION`                | Precise geofence checks                                    |
| `ACCESS_COARSE_LOCATION`              | Fallback location                                          |
| `ACCESS_BACKGROUND_LOCATION`          | Monitor location while app is backgrounded                 |
| `FOREGROUND_SERVICE`, `..._LOCATION`  | Keep location updates alive                                |
| `POST_NOTIFICATIONS`                  | Show notifications on Android 13+                          |
| `RECEIVE_BOOT_COMPLETED`              | Re-arm scheduled notifications after reboot                |
| `WAKE_LOCK`, `VIBRATE`                | Notification delivery                                      |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`| Prompt user to exempt the app from battery optimization    |

## 4. Runtime permission flow

Permissions are requested progressively, never all at once on first launch:

1. **Notifications** — requested when the user enables notifications in Settings, or on first reminder creation (Android 13+ only; older versions grant at install).
2. **Location (while in use)** — requested by `LocationService.requestPermission()` when entering the map picker or starting geofence monitoring.
3. **Background location ("Allow all the time")** — requested separately via `LocationService.requestBackgroundPermission()`; Android requires this to be a distinct, user-initiated step.

The Settings screen surfaces live permission status and deep-links to system settings when a permission is permanently denied.

## 5. Background location & geofencing

`GeofenceService` (`lib/services/geofence_service.dart`) subscribes to a `Geolocator` position stream with a 25 m distance filter. On each update it computes the Haversine distance to every enabled, non-completed, non-archived reminder and fires a local notification when the device is within the reminder's radius.

**Duplicate suppression**: a `triggered` Hive box stores the last-fired timestamp per reminder. A reminder will not re-fire within the cooldown window (`AppConstants.cooldownPerReminder`, default 2 hours). This survives app restarts because the box is persisted on disk.

**After reboot**: the `ScheduledNotificationBootReceiver` is registered for `BOOT_COMPLETED`, and monitoring resumes the next time the app is opened. For always-on, OS-level geofencing that runs with the app fully closed, Android's native Geofencing API or a persistent foreground service would be required — this is intentionally avoided here to stay battery-friendly and within free-tier constraints. The current design covers the common case (app running or recently used) while keeping battery impact low.

## 6. Battery optimization

Aggressive OEM battery managers (Xiaomi, Oppo, Samsung, etc.) can kill background location. The Settings screen includes a **Battery optimization guide** that walks the user through allowing unrestricted background activity, and a button that opens the app's system settings page.

## 7. Notification channels

Two channels are created on startup in `NotificationService.init()`:

- `georeminder_geofence_channel` — high importance, used for geofence triggers
- `georeminder_default_channel` — default importance, general/FCM messages

The FCM default channel is also declared via a `meta-data` tag in the manifest.

## 8. Build & run

```bash
flutter pub get
flutter run                 # debug on connected device
flutter build apk --release # release APK
```

If you see a Google Services error, confirm `google-services.json` is present and its `package_name` matches `com.southco.georeminder`.
