# Avadi 46 Kural — We the Leader

A Flutter starter app for residents to browse civic-service categories and submit and track local issue reports. The current build is a **front-end demo**: it keeps sample reports in memory only and does not connect to a municipal service or backend.

## Run on Android

1. Install the Flutter SDK and Android Studio (including an Android SDK and emulator/device).
2. From this repository root, generate the Android platform scaffolding once:

   ```bash
   flutter create --platforms=android --project-name avadi_46_kural .
   ```

   Keep the existing `lib/main.dart` and `pubspec.yaml` if the generator asks about overwriting them.
3. Fetch dependencies and run:

   ```bash
   flutter pub get
   flutter run
   ```

## Google Play release

A Play Store release is **not ready yet**. Before publishing, the project needs a production backend and API, real authentication and report persistence, privacy and data-retention policies, location/photo permissions only if needed, app icon and store screenshots, a unique Android application ID, signing key, and Play Console listing/compliance declarations. Review and test the app on supported Android devices, then build a signed Android App Bundle (`.aab`) using Flutter's release build instructions. Never commit signing keys or credentials.

## Current prototype features

- Home dashboard with civic-service categories.
- Issue submission form with category, description, and area validation.
- In-memory sample report list with status and reference IDs.
- Bottom navigation for Home, My reports, Services, and Profile.

## Project

- Flutter / Dart
- App display name: Avadi 46 Kural
- Suggested Android project name: `avadi_46_kural`
