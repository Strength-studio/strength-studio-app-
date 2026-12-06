# Strength Studio Mobile (`strength-studio-app-`)

Dedicated Flutter mobile repository for **Strength Studio** (Client and Coach experiences on iOS, Android, and Web preview).

This repository was extracted with preserved Git history (`git subtree split --prefix=apps/mobile`) from [`Strength-studio/strength-studio-backend`](https://github.com/Strength-studio/strength-studio-backend) at qualified commit `be37a8a550f5723828d3e7a53409e3b7465752ea` (`codex/master-integration-release-20261205`).

---

## Repository Ownership

- **Owned here (`strength-studio-app-`):** Flutter application (`lib/`, `test/`, `assets/`), Android & iOS native configurations (`android/`, `ios/`), mobile CI & release-qualification scripts (`scripts/ci/`, `scripts/release/`), mobile QA & store readiness checklists (`docs/qa/`), and versioned API contract verification (`contracts/openapi.snapshot.json`).
- **Owned by [`strength-studio-backend`](https://github.com/Strength-studio/strength-studio-backend):** NestJS API, Prisma/PostgreSQL schema & migrations, Admin/Staff web dashboard, authoritative OpenAPI generation (`packages/api-contract/openapi.json`), authentication/RBAC enforcement, financial ledgers, notifications/SMTP, and Hostinger KVM1 infrastructure.

---

## Quick Start (Development & Testing)

Prerequisites: Flutter `3.50.1` (Dart SDK matching `pubspec.lock`), Python `3.12+` (for CI/contract/qualification scripts), Java 17 (for Android builds), Xcode 26.3+ on macOS (for iOS builds).

```bash
# 1. Install locked Dart/Flutter dependencies
flutter pub get --enforce-lockfile

# 2. Static analysis & formatting check
flutter analyze
dart format --output=none --set-exit-if-changed lib test

# 3. Run Flutter unit & widget tests
flutter test

# 4. Verify mobile API paths against versioned backend OpenAPI snapshot
python3 scripts/ci/verify_api_contract.py

# 5. Run Python CI & release-qualification unit tests
python3 -m unittest discover -v -s scripts/ci -p 'test_*.py'
python3 -m unittest discover -v -s scripts/release -p 'test_*.py'

# 6. Run locally against an isolated local backend (emulator/simulator only)
flutter run \
  --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1/ \
  --dart-define=ALLOW_LOCAL_HTTP=true
```

---

## Documentation Index

- [Architecture & Boundaries](docs/architecture.md)
- [API Integration & Contract Sync](docs/api-integration.md)
- [Environment Configuration & Security](docs/environment-configuration.md)
- [Mobile Security & Data Protection](docs/mobile-security.md)
- [Android Build & Testing](docs/android-build-and-testing.md)
- [iOS Build & Testing](docs/ios-build-and-testing.md)
- [QA & Store Readiness Checklists](docs/qa/README.md)
- [Repository Extraction Provenance](docs/repository-extraction-provenance.md)
