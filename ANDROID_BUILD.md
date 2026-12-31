# Visit Notes 2.0 — Android APK Build Guide

This project is pre-configured with branded adaptive app icons, native & animated splash screens, **About** and **Privacy Policy** pages, SQLite storage, and release signing hooks.

## 1. Prerequisites
Install on your build machine (Android Studio or CLI):
- **Flutter SDK** (`^3.14.3` Dart SDK compatible)
- **Java JDK 17**
- **Android SDK** & Platform Tools (configured via `flutter doctor`)

## 2. Verify Project & Tests
```bash
cd visit_notes_2
flutter pub get
flutter analyze
flutter test
```

## 3. Build an Installable APK (Testing)
```bash
# Debug APK
flutter build apk --debug

# Release APK (uses debug signing automatically if android/key.properties is absent)
flutter build apk --release

# Smaller per-ABI release APKs
flutter build apk --split-per-abi --release
```
Output path:
- `build/app/outputs/flutter-apk/app-release.apk`

## 4. Configure Release Signing (Play Store / Production)
1. Generate an upload keystore:
   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copy `android/key.properties.example` to `android/key.properties` and fill in your real passwords and alias.
   *(Both `key.properties` and `*.jks` are ignored by `android/.gitignore` — never commit them.)*
3. Build the Play Store App Bundle:
   ```bash
   flutter build appbundle --release
   ```
Output path:
- `build/app/outputs/bundle/release/app-release.aab`

## Included Branding Assets
- Adaptive icons: `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher*.xml`
- Density PNGs (`mdpi` → `xxxhdpi`): `ic_launcher.png`, `ic_launcher_round.png`, `ic_launcher_foreground.png`
- Play Store 512×512 icon: `assets/icon/app_icon_512.png`
- Native splash emblem: `android/app/src/main/res/drawable/ic_splash_logo.png`
- Android 12+ splash config: `android/app/src/main/res/values-v31/styles.xml`
