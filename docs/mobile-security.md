# Mobile Security & Data Protection

## Controls Implemented

- **Transport Security:**
  - Android: `android:usesCleartextTraffic="false"` in `android/app/src/main/AndroidManifest.xml` (cleartext allowed only in `src/debug/AndroidManifest.xml`).
  - iOS: App Transport Security (ATS) enforced; `NSAllowsArbitraryLoads` is prohibited and checked by `scripts/release/mobile_readiness.py`.
- **On-Device Data & Backup Hardening:**
  - Android: `android:allowBackup="false"`, `android:fullBackupContent="false"`, and API 31+ `android/app/src/main/res/xml/data_extraction_rules.xml` excluding `root`, `file`, `database`, `sharedpref`, and `external` from both cloud backup and device transfer.
  - iOS: `ios/Runner/AppDelegate.swift` clears stale Keychain items on fresh install; `ios/Runner/PrivacyInfo.xcprivacy` declares `NSPrivacyTracking = false`, `UserDefaults` (`CA92.1`), and account-linked fitness/identity data types; `Info.plist` sets `ITSAppUsesNonExemptEncryption = false`.
- **Signing & Secret Hygiene:**
  - `android/.gitignore` and `ios/.gitignore` exclude `key.properties`, `*.jks`, `*.keystore`, `*.p12`, and `*.mobileprovision`.
  - `.github/workflows/mobile-ci.yml` runs a tracked-file and regex secret scan on every commit and PR.
  - Android release builds enable R8 code shrinking and resource shrinking (`isMinifyEnabled = true`, `isShrinkResources = true`, `proguard-rules.pro`).
- **Session & Role Safety:**
  - Logout clears all in-memory state, private navigation routes, and secure storage tokens.
  - Expired/revoked sessions immediately return the user to sign-in on `401`.
