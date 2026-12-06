# Environment Configuration & Build-Time Validation

All environment targets are configured explicitly via Flutter `--dart-define` flags (see `.env.example` for sanitized placeholders). **Never commit real credentials, production secrets, or signing keystores.**

## Supported Environments

| Environment | `API_BASE_URL` | `ALLOW_LOCAL_HTTP` | Guardrails |
|---|---|---|---|
| **Local Dev** | `http://127.0.0.1:3000/api/v1/` (or emulator loopback) | `true` | Debug builds only (`android/app/src/debug/AndroidManifest.xml`); never shippable |
| **Automated CI / Qualification** | `https://studio.example.invalid/api/v1/` | `false` | Non-production `.invalid` origin; rejected by distribution checks |
| **Isolated Demo / Trial** | `https://<approved-trial-host>/api/v1/` | `false` | Explicit HTTPS only; cannot silently fall back to production |
| **Staging** | `https://<approved-staging-host>/api/v1/` | `false` | Explicit HTTPS only; verified against staging backend |
| **Production** | `https://<approved-production-host>/api/v1/` | `false` | Explicit owner-approved HTTPS origin; `scripts/release/mobile_readiness.py` rejects loopback, private IPs, and `.invalid`/`.example` hosts for distribution builds |

## Fail-Closed Validation Rules

1. Missing or malformed `API_BASE_URL` fails fast at startup (`lib/api.dart`) rather than silently defaulting to a hardcoded live server.
2. Release builds reject plaintext `http://` (`usesCleartextTraffic="false"` on Android; ATS enabled with zero `NSAllowsArbitraryLoads` on iOS).
3. Android release signing is strictly opt-in (`-PrequireReleaseSigning=true` fails fast if `android/key.properties` or `ANDROID_KEYSTORE_*` env vars are absent; release builds **never** fall back to the debug keystore).
