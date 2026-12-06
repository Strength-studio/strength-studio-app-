# Mobile QA & Store Readiness Checklists

This directory owns all mobile-specific quality assurance, device acceptance, and store preparation documentation extracted from `strength-studio-backend`:

- [S18 Mobile Release Checklist](S18-MOBILE-RELEASE-CHECKLIST.md)
- [Mobile UI Audit](mobile-ui-audit.md)
- [Android Release Testing Checklist](ANDROID-RELEASE-TESTING-CHECKLIST.md)
- [Android Signing Guide](ANDROID-SIGNING-GUIDE.md)
- [Android Data Safety Inputs](ANDROID-DATA-SAFETY-INPUTS.md)
- [Android Store Listing Checklist](ANDROID-STORE-LISTING-CHECKLIST.md)
- [iOS Readiness Audit](IOS-READINESS-AUDIT.md)
- [iOS Signing Guide](IOS-SIGNING-GUIDE.md)
- [iOS Device Acceptance](IOS-DEVICE-ACCEPTANCE.md)
- [iOS App Store Checklist](IOS-APP-STORE-CHECKLIST.md)

> **Qualification Boundary:** Automated CI verifies compilation, static analysis, 104 Flutter unit/widget tests, OpenAPI contract compatibility, unsigned Android 16 KiB alignment, and unsigned iOS `.xcarchive` packaging. Physical iOS/Android device acceptance and store signing remain explicit owner-controlled gates prior to public distribution.
