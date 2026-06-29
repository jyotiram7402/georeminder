# Firebase setup

GeoReminder uses Firebase Authentication, Cloud Firestore, and Firebase Cloud Messaging. All of these are available on the Firebase **Spark (free) plan** — no billing required.

## 1. Create the project

1. Sign in at <https://console.firebase.google.com>.
2. Click **Add project**, name it (for example `georeminder`), and continue without Google Analytics if you prefer.

## 2. Enable Authentication

In **Build -> Authentication -> Sign-in method**, enable:

- **Email/Password**
- **Google** — add your support email; the default Web SDK configuration is fine.

If you want Google sign-in on Android, you must also add your debug SHA-1 (and later, release SHA-1) fingerprints to the Android app in **Project Settings -> General -> Your apps**.

```bash
# Get debug SHA-1
cd android
./gradlew signingReport
```

## 3. Add an Android app

In **Project Settings -> General -> Your apps**, add an Android app with:

- Package name: `com.jyotiram.georeminder` (keep this consistent with `android/app/build.gradle`).
- SHA-1: your debug fingerprint from step 2.

Download `google-services.json` and place it at `android/app/google-services.json`. Do **not** commit it to the repository — `.gitignore` already excludes it.

## 4. Connect from Flutter

Install the FlutterFire CLI on your developer machine:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id>
```

This regenerates `lib/firebase_options.dart` with real values for every platform.

## 5. Cloud Firestore

In **Build -> Firestore Database**:

1. Click **Create database**.
2. Pick **Production mode** and choose a region close to your users (e.g. `asia-south1` for India).
3. Deploy the rules and indexes shipped with this repo:

```bash
firebase login
firebase use <your-project-id>
firebase deploy --only firestore:rules,firestore:indexes
```

Schema details live in [FIRESTORE_SCHEMA.md](FIRESTORE_SCHEMA.md).

## 6. Cloud Messaging

In **Engage -> Messaging**, FCM is enabled automatically as soon as your Android app is registered. The app initializes FCM on startup and registers a foreground handler in `lib/services/notification_service.dart`. No further configuration is required for local notifications.

If you plan to send broadcast push messages from the Firebase console, copy the FCM token printed by `FirebaseMessaging.instance.getToken()` (you can add a `print` for debugging) and target that token from the Firebase Console -> Cloud Messaging.

## 7. Free-tier limits to know

The Firebase Spark plan covers:

- Authentication: 50k MAU
- Firestore: 50k reads, 20k writes, 20k deletes per day
- FCM: unlimited

For an app at the scale we expect (per-user reminder lists), these are generous. If you exceed limits you can upgrade to Blaze and set a budget alert at $0 — but it should not be necessary for personal or small-team usage.
