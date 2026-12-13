# Threat Model - Campus Notify

Scope: Android build of `campus_notify` (see README). Backend and authentication
are mocks, so server-side controls are assumed but not verified.

## 1. What is protected (assets)

| ID | Asset | Where it lives | Sensitivity |
|---|---|---|---|
| A1 | Access and refresh tokens | `flutter_secure_storage` (Android Keystore) | Restricted |
| A2 | Notes (title, body) | SQLite `campus_notes.db`, app-private storage | Confidential |
| A3 | FCM registration token and topic subscription | Firebase Messaging | Internal |
| A4 | Analytics and Crashlytics data | Firebase | Internal |
| A5 | Release signing key | Not created yet (release uses the debug key) | Restricted |
| A6 | Firebase config (`google-services.json`) | Repository | Internal |

## 2. Who might abuse it

- A person with physical access to a lost or rooted phone.
- An attacker on the same network (public Wi-Fi).
- A sender of crafted push or deep-link data.
- Someone who decompiles the APK.
- A malicious or outdated dependency (supply chain).

## 3. Threats, existing controls and initial risk

| Asset | Threat | Attack path | Existing control | Likelihood | Impact | Initial risk |
|---|---|---|---|---|---|---|
| A1 | Token theft | Rooted device, backup extraction | Secure storage; backup setting not restricted | Medium | High | High |
| A1 | Token in logs | Debug output, crash reports | No token logging found in reviewed files | Low | High | Medium |
| A2 | Notes read from storage | Rooted device, backup | App-private storage only; no encryption | Medium | Medium | Medium |
| A3/A4 | Over-collection of data | Analytics events, error reports | Only `screen_name` is logged | Low | Medium | Low |
| Navigation | Forced navigation by crafted notification data | FCM `route` field passed to the router | None (any route accepted) | Medium | Medium | Medium |
| Network | Traffic interception | Cleartext or untrusted CA | HTTPS URL, no explicit network policy | Low | High | Medium |
| Binary | Easy reverse engineering | Decompiling release APK | None (no obfuscation) | High | Low | Medium |
| Config | Hardcoded endpoint, secrets | Source or APK inspection | Base URL hardcoded in source | Medium | Low | Low |
| Supply chain | Vulnerable dependency | Outdated packages | None in CI | Medium | Medium | Medium |
| A5 | Debug-signed release | Anyone can re-sign an APK | Distribution limited to invited testers | Low | Medium | Medium |

Likelihood and impact are my own estimates for a coursework app, not measured values.

## 4. Controls to add

See `security-review.md` (SEC-001 to SEC-009) and `risk-register.md` for what
is fixed and what is accepted.
