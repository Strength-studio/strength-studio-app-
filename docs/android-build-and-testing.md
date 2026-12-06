# Android Build, Qualification & Testing

## Toolchain Requirements

- Flutter `3.50.1`
- Java `17` (Temurin recommended)
- Android SDK with Build-Tools supporting `zipalign -P 16` (16 KiB native page alignment) and target SDK / API 36 compatibility.

## Local & CI Verification Commands

```bash
# Locked dependency install, analysis, formatting, and widget tests
flutter pub get --enforce-lockfile
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test

# Debug APK (isolated non-production origin)
python3 scripts/ci/android_build.py -- \
  flutter build apk --debug --dart-define=API_BASE_URL=https://studio.example.invalid/api/v1/

# Unsigned Release APK & AAB (R8 minified, zero debug signing fallback)
python3 scripts/ci/android_build.py -- \
  flutter build apk --release --dart-define=API_BASE_URL=https://studio.example.invalid/api/v1/
python3 scripts/ci/android_build.py -- \
  flutter build appbundle --release --dart-define=API_BASE_URL=https://studio.example.invalid/api/v1/

# Verify unsigned artifacts, zero embedded signing cert, and 16 KiB ELF alignment
STUDIO_QUALIFICATION_API_ORIGIN=https://studio.example.invalid/api/v1/ \
  python3 scripts/release/package_android_qualification.py
```

## Owner-Signed Release Builds (External Prerequisite)

Store-signed builds require the studio owner's private upload keystore (never committed to Git). See [`docs/qa/ANDROID-SIGNING-GUIDE.md`](qa/ANDROID-SIGNING-GUIDE.md) and pass `-PrequireReleaseSigning=true` with `android/key.properties` or `ANDROID_KEYSTORE_*` environment variables configured locally or in a protected release environment.
