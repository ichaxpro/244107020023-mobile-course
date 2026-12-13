# Week 15 - Secure Mobile Development


## Scope

- In scope: the Android build of Campus Notify (authentication flow, token
  storage, FCM deep links, local notes database, Firebase telemetry, release
  configuration, CI).
- Out of scope: any real backend (the API and authentication are mocks), iOS,
  and third-party services beyond Firebase.
- Testing was done only on this project, own device/emulator, with no real
  personal data.

## Documents

| File | Content |
|---|---|
| `docs/threat-model.md` | Assets, threats, existing controls, initial risk |
| `docs/security-review.md` | Findings SEC-001 to SEC-009, evidence, fixes, status |
| `docs/risk-register.md` | Residual risks and accepted risks |
| `screenshots/` | Redacted evidence (only what was really captured) |

## Hardening changes (branch `feat/week15-secure-mobile-development`)

| Finding | Change |
|---|---|
| SEC-001 | `allowBackup="false"`, cleartext traffic disabled, `network_security_config.xml` |
| SEC-002 | Release builds use `--obfuscate --split-debug-info` (local and CI) |
| SEC-003 | API base URL comes from `--dart-define=API_BASE_URL`, HTTPS enforced by assert |
| SEC-004 | Notification routes limited to `/announcement/<number>` |
| SEC-005 | `TokenStore` became an interface; refresh key typo fixed; real unit tests |
| SEC-009 | CI reports outdated dependencies |

## Summary of results

> Fill this in only after verification. Status of each fix is tracked in
> `docs/security-review.md`.

## AI usage

See the "Penggunaan AI" section in `docs/security-review.md`.
