# Strength Studio Mobile — Architecture

## 1. High-Level Structure

`strength-studio-app-` is a thin, role-scoped Flutter client for **Client** and **Coach** users. All business rules, entitlement balances, financial ledgers, RBAC enforcement, and audit trails are authoritative in `strength-studio-backend`.

```
lib/
├── main.dart               # App bootstrap, secure session restore, role routing
├── api.dart                # HTTPS REST client, token refresh rotation, Idempotency-Key retries
├── navigation.dart         # Role-scoped navigation shell (clears private routes on logout)
├── records.dart            # Server-cursor paginated record loader with safe retry
├── design_system.dart      # Brand palette, typography (29LTAdir), spacing, contrast tokens
├── language.dart           # English/Arabic (EN/AR) locale state & RTL directionality
├── strings.dart            # Bilingual UI copy
├── attendance_policy.dart  # Client-side UI guards matching server attendance return/reaffirm rules
├── client.dart             # Client home, bookings, memberships, notifications
├── client_views.dart       # Client finance, installments, credit, refunds, profile, recovery
├── coach.dart              # Coach assigned clients, Riyadh schedule, roster & attendance submission
└── coach_finance.dart      # Coach own private commission profile & payment history (read-only)
```

## 2. Authority & Isolation Invariants

- **No direct database access:** Mobile communicates strictly over HTTPS REST (`/api/v1/*`) with `strength-studio-backend`.
- **Server-derived state:** Session balances, membership validity (`Asia/Riyadh`), installment schedules, and verified attendance outcomes are always rendered from server responses, never computed authoritatively on-device.
- **Role isolation:**
  - **Client** sees only own profile, bookings, memberships/entitlements, payments/installments/credit/refunds, and inbox.
  - **Coach** sees only explicitly Admin-assigned clients, own scheduled sessions, attendance submission/reaffirmation (no Admin verification authority), and own read-only commission profile (`GET /api/v1/coach/commissions*`). Coaches never access Client payment/installment ledgers or Admin commission management (`/api/v1/admin/commissions`).
  - **Admin/Staff** operational workspaces live exclusively in the web Dashboard (`apps/dashboard` in `strength-studio-backend`).
- **Push notifications:** Currently disabled by design until an external push provider is approved and commissioned; in-app inbox notifications remain fully operational.
