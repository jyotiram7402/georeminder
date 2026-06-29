# Troubleshooting guide

A self-service reference for cloning, building, and running **GeoReminder** on your personal machine. Each entry is **Symptom → Cause → Fix**. Work top-to-bottom; the order roughly matches the order you'll hit them.

> Golden rule: read the **last 15 lines** of any failed command. Flutter/Gradle errors almost always name the exact file, plugin, or missing config on the final lines.

---

## 0. First-time setup checklist

Do these once after cloning, in order:

```bash
flutter --version          # confirm >= 3.32 (see "SDK version" below)
flutter pub get            # download dependencies
flutterfire configure      # write real Firebase keys (see Firebase section)
flutter run                # build + launch on a connected device/emulator
```

If `flutter run` works, you're done. If not, find your error below.

---

## 1. Git & GitHub push issues

### "refusing to allow a Personal Access Token to create or update workflow ... without `workflow` scope"
- **Cause:** Your token lacks the `workflow` scope; GitHub blocks pushes that touch `.github/workflows/`.
- **Fix A (keep CI):** GitHub → Settings → Developer settings → Personal access tokens (classic) → your token → tick **`workflow`** → Update token → `git push` again.
- **Fix B (push without it):** `git rm .github/workflows/ci.yml && git commit --amend --no-edit && git push`. Re-add the file later via GitHub's web UI.

### "Authentication failed" / "could not read Username"
- **Cause:** Wrong or expired token, or no credential helper.
- **Fix:** Use a Personal Access Token as the password (not your GitHub account password). On Windows, clear the stale entry in **Credential Manager → Windows Credentials → git:https://github.com** and push again to be re-prompted.

### "Updates were rejected because the remote contains work you do not have"
- **Cause:** The remote already has commits.
- **Fix:** `git pull --rebase origin main` then push. Only use `git push --force` if you are 100% sure you want to overwrite the remote.

### "src refspec main does not match any"
- **Cause:** You're on `master` but pushing `main` (or vice-versa).
- **Fix:** `git branch -M main` then `git push -u origin main`.

---

## 2. Flutter / Dart SDK version

### "The current Dart SDK version is X. Because georeminder requires SDK >=3.5.0 ..."
- **Cause:** Your Flutter is too old.
- **Fix:** `flutter upgrade` (needs Flutter 3.32+ / Dart 3.5+; built and tested against stable 3.44.4). Verify with `flutter --version`.

### "Flutter SDK not found" / `flutter` is not recognized
- **Cause:** Flutter isn't on your PATH.
- **Fix:** Add the `flutter/bin` folder to your system PATH, restart the terminal, run `flutter doctor`.

### Run `flutter doctor` first for any vague tooling problem
It tells you exactly what's missing (Android toolchain, licenses, device). Accept Android licenses with:
```bash
flutter doctor --android-licenses
```

---

## 3. `flutter pub get` fails

### "version solving failed"
- **Cause:** A dependency version conflict, usually after editing `pubspec.yaml`.
- **Fix:** `flutter pub get` reads the error — it names the two packages that conflict. Loosen one constraint (e.g. `^x.y.z`) or run `flutter pub upgrade --major-versions`. If stuck, delete `pubspec.lock` and retry.

### Network / proxy / TLS errors during pub get
- **Cause:** Firewall or no internet.
- **Fix:** Check connectivity. Behind a proxy, set `HTTPS_PROXY`. As a mirror you can set `PUB_HOSTED_URL` / `FLUTTER_STORAGE_BASE_URL`.

---

## 4. Gradle wrapper missing (expected — this repo is text-only)

### "Could not find or load main class org.gradle.wrapper.GradleWrapperMain" or no `gradlew`
- **Cause:** `android/gradle/wrapper/gradle-wrapper.jar` and `gradlew` can't be stored as text, so they aren't in the repo.
- **Fix (pick one):**
  - **Android Studio:** open the project; the first Gradle sync creates the wrapper automatically.
  - **System Gradle:** `cd android && gradle wrapper --gradle-version 8.14`
  - Do **NOT** run `flutter create .` to fix this — it overwrites the customized `AndroidManifest.xml`, `build.gradle.kts`, and `MainActivity.kt`.

---

## 5. Java / Gradle / Android Gradle Plugin

### "Android Gradle plugin requires Java 17 (or higher)" / "Unsupported class file major version"
- **Cause:** Wrong JDK. This project builds with **JDK 21**.
- **Fix:** Install JDK 21. In Android Studio: Settings → Build Tools → Gradle → set **Gradle JDK = 21**. From CLI, set `JAVA_HOME` to a JDK 21 path.

### "Minimum supported Gradle version is X" / AGP–Gradle mismatch
- **Cause:** Wrapper/Gradle version mismatch with the Android Gradle Plugin (8.11).
- **Fix:** This repo pins Gradle **8.14** in `android/gradle/wrapper/gradle-wrapper.properties`. Regenerate the wrapper (Section 4) so it matches.

### Gradle build hangs or runs out of memory
- **Fix:** `android/gradle.properties` already sets a 4 GB heap. Lower it if your machine has less RAM, or close other apps. Try `flutter clean` then rebuild.

---

## 6. Firebase configuration (most common runtime blocker)

### App crashes immediately: "No Firebase App '[DEFAULT]' has been created" / "FirebaseOptions ... not configured"
- **Cause:** `lib/firebase_options.dart` still has placeholder keys.
- **Fix:** Run `flutterfire configure --project=<your-project-id>`. This regenerates `firebase_options.dart` with real values. (See `docs/FIREBASE_SETUP.md`.)

### Android build fails: "File google-services.json is missing"
- **Cause:** The Google Services Gradle plugin needs `android/app/google-services.json`.
- **Fix:** Download it from the Firebase console (Project settings → your Android app, package `com.jyotiram.georeminder`) and place it at `android/app/google-services.json`. It's git-ignored, so it won't be in a fresh clone.

### "No matching client found for package name 'com.jyotiram.georeminder'"
- **Cause:** The `google-services.json` was generated for a different package.
- **Fix:** In Firebase, register an Android app with **exactly** `com.jyotiram.georeminder`, then re-download the JSON.

---

## 7. Authentication problems

### Email/password login throws but credentials are correct
- **Cause:** Email/Password provider not enabled.
- **Fix:** Firebase console → Authentication → Sign-in method → enable **Email/Password**.

### Google Sign-In opens, you pick an account, then it fails silently / "ApiException: 10"
- **Cause:** Missing **SHA-1 / SHA-256** fingerprint in Firebase. This is the #1 Google Sign-In gotcha.
- **Fix:**
  1. Get your debug fingerprint:
     ```bash
     cd android && ./gradlew signingReport
     ```
     (or use `keytool` on the debug keystore)
  2. Firebase console → Project settings → your Android app → **Add fingerprint** → paste SHA-1 (and SHA-256).
  3. **Re-download `google-services.json`** and replace the old one.
  4. Also enable the **Google** provider under Authentication → Sign-in method.

### Password reset email never arrives
- **Cause:** Spam folder, or the email isn't a registered user.
- **Fix:** Check spam; confirm the address exists in Authentication → Users.

---

## 8. Firestore

### "PERMISSION_DENIED: Missing or insufficient permissions"
- **Cause:** Either you're not signed in, or the security rules aren't deployed.
- **Fix:** Deploy rules: `firebase deploy --only firestore:rules`. Confirm the user is authenticated (rules require `request.auth.uid == userId`). See `docs/FIRESTORE_SCHEMA.md`.

### "The query requires an index" (with a console link)
- **Cause:** A composite index isn't created yet.
- **Fix:** Click the link in the error to auto-create it, **or** deploy ours: `firebase deploy --only firestore:indexes`.

### Data doesn't sync but no error
- **Cause:** Offline cache is serving stale data, or no connectivity.
- **Fix:** The app is offline-first (Hive + Firestore cache). Reconnect to the internet; writes flush automatically. Pull-to-refresh or restart to force a re-read.

---

## 9. Location & geofencing

### Map picker / nearby reminders show nothing; no location
- **Cause:** Location permission denied or location services off.
- **Fix:** Grant location permission when prompted. On the device: Settings → Apps → GeoReminder → Permissions → **Location → Allow**. Ensure system **Location** is turned on.

### Geofence notifications don't fire in the background
- **Cause:** Background location not granted, or the OS killed the app to save battery.
- **Fix:**
  1. Grant **"Allow all the time"** location (a separate step from "while using").
  2. Disable battery optimization for the app (Settings → Apps → GeoReminder → Battery → **Unrestricted**). The in-app Settings screen has a guide + shortcut button.
  - Note (by design): full geofencing works while the app is running or recently backgrounded; always-on closed-app geofencing isn't implemented to stay battery-friendly. See `docs/ANDROID_SETUP.md` §5.

### "MissingPluginException" for geolocator after adding it
- **Fix:** Stop the app fully and do a cold `flutter run` (hot reload doesn't register new plugins). If it persists: `flutter clean && flutter pub get`.

---

## 10. Notifications

### No notifications on Android 13+ (API 33+)
- **Cause:** The runtime `POST_NOTIFICATIONS` permission wasn't granted.
- **Fix:** Toggle notifications on in the app's Settings screen (it requests the permission), or grant it in system app settings.

### Build error mentioning desugaring / `java.time`
- **Cause:** `flutter_local_notifications` needs core-library desugaring.
- **Fix:** Already enabled in `android/app/build.gradle` (`coreLibraryDesugaringEnabled true` + `desugar_jdk_libs`). If you edited that file, restore those lines. Then `flutter clean`.

---

## 11. Maps (OpenStreetMap) tiles

### Map is blank / grey tiles
- **Cause:** No internet, or the tile server rejected the request.
- **Fix:** Check connectivity. We send a `userAgentPackageName` as required by OSM policy. For heavy use, OSM may rate-limit — consider a tile mirror and pass it via the `NOMINATIM_BASE_URL` / tile config (see `docs/ENVIRONMENT.md`).

### Location search returns nothing
- **Cause:** Nominatim usage policy requires a valid User-Agent, or you're rate-limited.
- **Fix:** Set a real `NOMINATIM_USER_AGENT` via `--dart-define` (see `.env.example`). Don't spam requests; the app already debounces.

---

## 12. minSdk / build config

### "uses-sdk:minSdkVersion 16 cannot be smaller than version 23"
- **Cause:** A plugin requires API 23+.
- **Fix:** This project sets `minSdk 23` in `android/app/build.gradle`. Don't lower it.

### "Duplicate class" / dexing errors
- **Fix:** `multiDexEnabled true` is already set. Try `flutter clean`, delete `android/.gradle` and `build/`, then rebuild.

---

## 13. General "nothing makes sense anymore" reset

When a build is in a weird state, this clears caches without touching your code:

```bash
flutter clean
flutter pub get
# optional, heavier:
# delete the android/.gradle and build/ folders
flutter run
```

In Android Studio: **File → Invalidate Caches / Restart**, then **Build → Clean Project** and re-sync Gradle.

---

## 14. Where to get unstuck on your own

- The error's **last lines** name the cause — paste them verbatim into a search engine.
- `flutter doctor -v` for tooling problems.
- `flutter analyze` to find Dart errors without building.
- Project docs: `docs/FIREBASE_SETUP.md`, `docs/ANDROID_SETUP.md`, `docs/BUILD_INSTRUCTIONS.md`, `docs/FIRESTORE_SCHEMA.md`, `docs/ENVIRONMENT.md`, `docs/ARCHITECTURE.md`.
- Official: [flutter.dev/docs](https://docs.flutter.dev), [firebase.flutter.dev](https://firebase.flutter.dev), and each plugin's pub.dev page.
- The GitHub Actions log (Actions tab) reproduces a clean-machine build and pinpoints config gaps.
