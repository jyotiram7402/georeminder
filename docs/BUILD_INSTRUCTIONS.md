# Build, run & deploy

A complete checklist to take this repository from clone to a release build.

## 0. Environment

| Tool             | Version                         |
| ---------------- | ------------------------------- |
| Flutter SDK      | stable 3.44.4 (>= 3.32)         |
| Dart             | bundled with Flutter (>= 3.5)   |
| Android SDK      | API 36, build-tools 36          |
| JDK              | 21                              |
| Android Gradle Plugin | 8.11 (pinned in `settings.gradle.kts`) |
| Kotlin           | 2.2 (pinned in `settings.gradle.kts`)   |
| Gradle           | 8.14 (pinned in `gradle-wrapper.properties`) |
| Firebase CLI     | latest (`npm i -g firebase-tools`) |
| FlutterFire CLI  | `dart pub global activate flutterfire_cli` |

> The Android build uses the modern **Kotlin DSL** Gradle files (`settings.gradle.kts`, `build.gradle.kts`, `app/build.gradle.kts`) — the current official Flutter template. JDK 21 is the build toolchain; the app compiles to Java 17 bytecode for broad library compatibility.

Verify:

```bash
flutter --version
flutter doctor
```

## 1. Install dependencies

```bash
flutter pub get
```

## 1a. First-time platform scaffolding (binary files)

This repository is text-only by design (it was generated on a restricted machine). Two **binary** artifacts that cannot be stored as text must be materialized once on your build machine:

1. **Gradle wrapper jar** — `android/gradle/wrapper/gradle-wrapper.jar` plus the `gradlew` / `gradlew.bat` scripts.
2. **App launcher icon PNGs** — optional; the project already ships **XML adaptive icons** (`res/mipmap-anydpi*/ic_launcher.xml`) so no PNGs are required to build or install.

The Gradle wrapper version is pinned in `android/gradle/wrapper/gradle-wrapper.properties` (Gradle 8.14). Generate the wrapper using whichever you have:

- **Android Studio (recommended)** — Open the `android/` folder (or the project root); Android Studio reads the pinned properties and creates the wrapper on first Gradle sync. This does not touch any of the customized files in this repo.
- **System Gradle** — `cd android && gradle wrapper --gradle-version 8.14`
- **Flutter** — `flutter build apk` will drive the Android build once the wrapper exists.

> Do **not** run `flutter create .` to fix this — it would overwrite the customized `AndroidManifest.xml`, `build.gradle.kts`, and `MainActivity.kt` in this repo. Use one of the wrapper-only options above.

`android/local.properties` (SDK + Flutter paths) is generated automatically by Flutter/Android Studio on first run and is git-ignored.

If you want raster launcher icons for older launchers, drop a 1024×1024 PNG at `assets/icon.png`, add `flutter_launcher_icons` to dev dependencies, and run its generator — entirely optional.

## 2. Generate code (optional)

The project ships with **hand-written Hive adapters**, so it compiles without code generation. If you later add `freezed`/`json_serializable`/Riverpod-generator annotations, run:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 3. Configure Firebase

```bash
flutterfire configure --project=<your-project-id>
```

This overwrites `lib/firebase_options.dart` with real keys. Then place `google-services.json` at `android/app/google-services.json`.

Deploy backend config:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

## 4. Run in development

```bash
flutter run                       # default device
flutter run -d <device-id>        # specific device
flutter run --release             # release-mode profiling
```

## 5. Static checks & tests

```bash
flutter analyze
flutter test
```

## 6. Build release artifacts

### APK (sideload / direct distribution)

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

### App Bundle (Google Play)

```bash
flutter build appbundle --release
# output: build/app/outputs/bundle/release/app-release.aab
```

> By default the release build is signed with the debug keystore (configured in `android/app/build.gradle.kts`) so it builds out-of-the-box. For Play Store distribution, create an upload keystore and a `android/key.properties`, then point a `release` signing config at it. **Never commit the keystore or `key.properties`** — both are git-ignored.

### Creating an upload keystore

```bash
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`android/key.properties`:

```
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=<absolute-path-to>/upload-keystore.jks
```

Then in `android/app/build.gradle.kts`, replace `signingConfig = signingConfigs.getByName("debug")` in the `release` block with a `release` signing config that reads `key.properties`.

## 7. Deploy to Google Play

1. Create an app in the [Google Play Console](https://play.google.com/console).
2. Upload the `.aab` to an internal testing track first.
3. Complete the Data Safety form — declare **Location** (used for app functionality, not shared) and that background location powers geofence reminders. Include a privacy policy URL (the in-app policy text is in `settings_screen.dart`; host a matching public page).
4. Roll out to production after testing.

## 8. GitHub workflow (your stated plan)

Since you are generating code on a restricted machine and building elsewhere:

```bash
git init
git add .
git commit -m "Initial GeoReminder app"
git branch -M main
git remote add origin <your-repo-url>
git push -u origin main
```

`.gitignore` already excludes build artifacts, `google-services.json`, keystores, and generated files. On your personal machine: clone, run steps 1–4, and you have a working app.

## Troubleshooting

| Symptom                                   | Fix                                                                 |
| ----------------------------------------- | ------------------------------------------------------------------- |
| `Default FirebaseOptions ... not configured` | Run `flutterfire configure`.                                     |
| Google Services plugin error              | Ensure `google-services.json` exists and package matches.           |
| Notifications silent on Android 13+       | Grant the notification permission (Settings screen toggle).         |
| Geofence never fires in background        | Grant "Allow all the time" location + disable battery optimization. |
| `MinSdkVersion` error                     | This app requires `minSdk 23`; lower values are unsupported.        |
| Desugaring error in local notifications   | Confirm `isCoreLibraryDesugaringEnabled = true` (already set).       |
