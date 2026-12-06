# API Integration & Contract Synchronization

## 1. Contract Ownership

- **Authoritative Source:** `Strength-studio/strength-studio-backend` owns the REST API contract (`packages/api-contract/openapi.json`, generated via `pnpm --filter @strength-studio/backend openapi`).
- **Mobile Snapshot:** `contracts/openapi.snapshot.json` holds the versioned OpenAPI snapshot validated by CI, with exact commit provenance recorded in `contracts/SOURCE.json`.
- **Automated Compatibility Gate:** `python3 scripts/ci/verify_api_contract.py` runs on every PR/push in `.github/workflows/mobile-ci.yml` to confirm:
  1. Every REST path referenced in `lib/*.dart` matches an explicit route in `contracts/openapi.snapshot.json`.
  2. Zero unauthorized Admin-only (`/api/v1/admin/commissions`, `/api/v1/operations/*`) or direct PostgreSQL connection strings appear in mobile code.

## 2. Synchronizing Contract Updates

When `strength-studio-backend` updates `packages/api-contract/openapi.json`:
1. Export the committed `packages/api-contract/openapi.json` from the target backend SHA into `contracts/openapi.snapshot.json`.
2. Update `contracts/SOURCE.json` with the exact 40-character `sourceCommitSha` and `sourceBranch`.
3. Update affected Dart API calls/models in `lib/` and widget/API tests in `test/`.
4. Run `python3 scripts/ci/verify_api_contract.py` and `flutter test` before opening a PR.

## 3. Core API Semantics Preserved by Mobile

- **Authentication & Refresh Rotation:** Access JWT + opaque refresh token stored in platform secure storage (iOS Keychain / Android EncryptedSharedPreferences). Refresh rotation is single-flight; logout sends the active session credentials (falling back to refresh token if access JWT is expired) and wipes local state.
- **Idempotency:** All state-changing requests (booking requests/cancellations, attendance submission/reaffirmation, refund requests, notification read/preferences) generate and retain a UUID `Idempotency-Key` across ambiguous-network retries so identical retries never duplicate writes.
- **Pagination:** Uses opaque server cursors (`nextCursor`, `after`, `limit`); failed pages retry with their original cursor without discarding loaded rows.
- **Currency & Timezone:** Monetary values are canonical two-decimal `SAR` strings (`"1500.00"`). Business dates and schedules use `Asia/Riyadh` (UTC+03:00) and ISO-8601 timestamps with explicit offsets.
- **Error Semantics:** HTTP `401` triggers clean session recovery/re-login; `403`/`404`/`409`/`429` surface localized EN/AR messages without fabricating unavailable server data.
