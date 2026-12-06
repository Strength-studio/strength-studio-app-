# Repository Extraction Provenance

## Extraction Summary

- **Source Repository:** `https://github.com/Strength-studio/strength-studio-backend`
- **Source Branch:** `codex/master-integration-release-20261205`
- **Source Commit SHA:** `be37a8a550f5723828d3e7a53409e3b7465752ea` (qualified code commit `361bd96`, 5/5 green CI; preceded by `43a3f15ddcf2a85363a4dcb6ae80db890c76c9cc`, 5/5 green CI)
- **Extracted Subtree:** `apps/mobile/` (106 files, 31 historical commits)
- **Extraction Method:** `git subtree split --prefix=apps/mobile` preserving all 31 original commit authors, timestamps, and commit messages, merged onto `strength-studio-app-` `origin/main` (`a3c28a7`) on branch `codex/initial-mobile-repository-extraction`.
- **Extracted Split Head SHA:** `9706c18be4fd360f102c14ed2f09642a600c01d5`
- **Additional Mobile-Owned Files Migrated:**
  - `scripts/ci/{android_build.py,test_android_build.py}`
  - `scripts/release/{ios_toolchain.py,mobile_readiness.py,package_android_qualification.py,package_ios_qualification.py,test_ios_toolchain.py,test_mobile_readiness.py,test_package_android_qualification.py}`
  - `docs/qa/*` (relocated from backend `docs/release/{ANDROID,IOS}-*.md`, `docs/milestone-4/mobile-ui-audit.md`, and `docs/milestone-5/S18-MOBILE-RELEASE-CHECKLIST.md`)
  - `contracts/openapi.snapshot.json` (versioned snapshot exported from backend `packages/api-contract/openapi.json` at `be37a8a550f5723828d3e7a53409e3b7465752ea`)

## Historical Commit Mapping (31 Preserved Commits)

| Backend Source SHA | Extracted Mobile SHA | Date | Author | Subject |
|---|---|---|---|---|
| `bb65344f6273` | `9706c18be4fd` | 2026-12-05 | kraken15th | fix: disclose account-linked fitness session data in iOS privacy manifest |
| `954c14ee545a` | `e35f18d9e87c` | 2026-12-05 | kraken15th | feat: add native registration and audited account request boundaries |
| `d6205b46c82f` | `52b4dd9bcfd8` | 2026-12-05 | kraken15th | fix: satisfy mobile test lint before native qualification |
| `9ad359fd93f3` | `d993c15b1279` | 2026-12-05 | kraken15th | feat: add private manual commissions and own Coach financial profiles |
| `fe261347da58` | `1b317a309d94` | 2026-12-05 | kraken15th | feat(release): prepare iOS privacy, unsigned archives and disabled push boundary |
| `afd825f1ffc2` | `4c18f8169391` | 2026-12-05 | kraken15th | fix(s18): update Android lint patch for Java 17 release builds |
| `2e2993704a44` | `9cb5a16cdae4` | 2026-12-05 | kraken15th | feat(s18): enforce approved attendance booking and dispute policy |
| `8961f99bd80b` | `fefea9bd71ad` | 2026-12-04 | kraken15th | feat(s18): launch candidate production mode, SMTP transport, KVM1 package, mobile release hardening & E2E journeys |
| `7557470759db` | `00df3b948e2f` | 2026-12-03 | kraken15th | fix(s17-e3): close actor, financial retry, mobile and backup gaps |
| `9318810b7fd5` | `69d0f73e74f0` | 2026-12-02 | kraken15th | test(s17-wave-e2): mount fresh StudioApp for offline cold-start test and align RE-E-L02 title |
| `ff0ca11bf5e7` | `c97150c625a1` | 2026-12-02 | kraken15th | test(s17-wave-e2): use distinct user for expired SETUP challenge and valid Flutter lifecycle transitions |
| `5e20c1f5ca7f` | `0aef12553ddd` | 2026-12-02 | kraken15th | test(s17-wave-e2): align Gate 2 challenge timestamps, mobile token string, Arabic label, and fresh CoachRoster key |
| `fef04972125a` | `0785604ca258` | 2026-12-02 | kraken15th | fix(s17-wave-e2): remove ambiguous flutter_localizations import and align Gate 2 User/ClientProfile fixture fields |
| `375a55115573` | `cb218bd21070` | 2026-12-02 | kraken15th | fix(s17-wave-e2): remediate all 7 independent review MEDIUM findings (RE-E-01..RE-E-07) and designated LOW findings (RE-E-L01..RE-E-L09) |
| `eaab30f9cea5` | `e966529b2bb7` | 2026-12-02 | kraken15th | test(s17-wave-e): satisfy membership_activation_shape_check and scroll/tab visibility in Wave E tests |
| `bda38d509dde` | `c7605356b541` | 2026-12-02 | kraken15th | fix(s17-wave-e): clear restoring flag when already signed in and align test fixture dates/slots |
| `ef5032b66221` | `5e92a869d7d3` | 2026-12-02 | kraken15th | fix(s17-wave-e): remediate all 15 independent adversarial findings (ADV-01..ADV-15) with migration #32 and full regression suites |
| `57c4f47b4dc2` | `1438fb657e45` | 2026-12-01 | kraken15th | fix(s17-d7): harden mobile native privacy, iOS Keychain/locales, offline cold start, resume /me, EN/AR errors & Coach RTL (F-19, F-21) |
| `d546467d44da` | `753648534dfe` | 2026-12-01 | kraken15th | style(s17-c1): use Dart 3.14 null-aware map elements in logout payload |
| `4dacb31cc681` | `ef091f8c1f0e` | 2026-12-01 | kraken15th | fix(s17-c1): enforce logout session ownership binding and harden async credential fencing |
| `69624dc493d7` | `07228fa5d26c` | 2026-12-01 | kraken15th | fix(s17-c1): align mobile/backend timestamp contract and harden mobile logout/auth reliability |
| `d091c306f096` | `354c61e8017c` | 2026-11-30 | kraken15th | docs(m4): align mobile entry-point handoffs with completed implementation and pending acceptance |
| `cb0dbb2f0dcf` | `0fec4cedb9ff` | 2026-11-30 | kraken15th | fix(m4): keep incomplete Membership types truthful and verify API build configuration |
| `f4929603661b` | `f147a56d6372` | 2026-11-30 | kraken15th | feat(m4): complete shared language, session and request draft reliability |
| `69a9b14c4c87` | `b39fb3274f66` | 2026-11-30 | kraken15th | feat(m4): polish scoped Coach schedule, roster and exact return review |
| `c34ae8f057ad` | `b30f763fd895` | 2026-11-30 | kraken15th | feat(m4): complete supported Client journeys with safe paginated histories and requests |
| `2cbe1356ffcc` | `7a5ffd52efe0` | 2026-11-30 | kraken15th | feat(m4): add branded design system and private role-aware mobile navigation |
| `02783cc71ea2` | `8f4e3a222e16` | 2026-11-30 | kraken15th | docs: record program regression and native validation boundaries |
| `1464fa438109` | `abdb8cf5ace4` | 2026-11-30 | kraken15th | feat(m3): integrate assigned Coach workflows and clear private mobile routes on logout |
| `9c8bbbd97759` | `26e2cfe3beea` | 2026-11-30 | kraken15th | feat(m3): deliver scoped Client booking requests and Flutter workflows |
| `d8390abca60b` | `bd3d47a9dede` | 2026-11-04 | kraken15th | Implement Strength Studio Foundation |

