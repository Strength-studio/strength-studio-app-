# iOS Build, Qualification & Testing

## Toolchain Requirements

- macOS runner / workstation with **Xcode 26.3+** (matching `.github/workflows/mobile-ci.yml`)
- Flutter `3.50.1`

## CI & Unsigned Qualification Commands

```bash
flutter pub get --enforce-lockfile

# Simulator debug compilation
flutter build ios --simulator --debug --no-codesign \
  --dart-define=API_BASE_URL=https://studio.example.invalid/api/v1/

# Device-target release compilation (no codesign)
flutter build ios --release --no-codesign \
  --dart-define=API_BASE_URL=https://studio.example.invalid/api/v1/

# Unsigned .xcarchive qualification (no IPA, no provisioning profile)
flutter build ipa --release --no-codesign \
  --dart-define=API_BASE_URL=https://studio.example.invalid/api/v1/
python3 scripts/release/package_ios_qualification.py
```

> **Important:** CI unsigned compilation proves Xcode/Swift/Flutter/PrivacyInfo build integrity only. It is **not** physical-device acceptance or App Store submission approval.

## Owner Signing, TestFlight & Physical Device QA (External Prerequisites)

Before TestFlight or App Store upload, the studio owner must:
1. Confirm final Apple Bundle Identifier and Team ID (`docs/qa/IOS-SIGNING-GUIDE.md`).
2. Complete physical iPhone QA (`docs/qa/IOS-DEVICE-ACCEPTANCE.md` and `docs/qa/S18-MOBILE-RELEASE-CHECKLIST.md`).
3. Review App Store Privacy & Export Compliance (`docs/qa/IOS-APP-STORE-CHECKLIST.md`).
