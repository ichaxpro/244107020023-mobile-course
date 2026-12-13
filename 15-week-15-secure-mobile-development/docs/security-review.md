# Security Review - Campus Notify

Method: static review of source and Android configuration, then dynamic checks
on my own build. Status values: **Open**, **Fix applied** (code changed, not yet
verified), **Verified**, **Accepted**.

Rules followed: only my own app, no real personal data, no tokens or API keys
in this document.

## Findings

### SEC-001 - Backup and cleartext not restricted (M8, M5)
- **Evidence (before):** `AndroidManifest.xml` had no `allowBackup`,
  `usesCleartextTraffic` or `networkSecurityConfig`. Dynamic check:
  `adb shell dumpsys package com.example.campus_notify | findstr /i "flags"`
  -> output (build lama yang terpasang di HP, 13 Des 2026):
  `pkgFlags=[ HAS_CODE ALLOW_CLEAR_USER_DATA ALLOW_BACKUP ]`
- **Impact:** app data may be included in backups; no explicit HTTPS-only policy.
- **Fix:** `allowBackup="false"`, `usesCleartextTraffic="false"`,
  `res/xml/network_security_config.xml` (cleartext off, system CAs only).
- **Verification (after):** same `dumpsys` command, `ALLOW_BACKUP` should be
  absent -> output (setelah memasang `app-release.apk` hasil build baru):
  `pkgFlags=[ HAS_CODE ALLOW_CLEAR_USER_DATA ]`. `ALLOW_BACKUP` sudah hilang,
  jadi bagian backup **terverifikasi**. Pengaturan cleartext dan
  `network_security_config` **belum diverifikasi** oleh pemeriksaan ini.
- **Status:** Fix applied

### SEC-002 - No obfuscation in release builds (M7)
- **Evidence (before):** `flutter build` commands (local and CI) had no
  `--obfuscate`. Check: `TODO: e.g. list of readable class names in the old APK`
- **Impact:** release code is easier to analyse. Obfuscation is not encryption.
- **Fix:** `--obfuscate --split-debug-info=build/symbols` in CI; symbols are
  uploaded as a separate artifact.
- **Verification (after):** build with `--obfuscate --split-debug-info` succeeded
  (APK 46.5 MB) and installed on the device. App still works on a device: `TODO`.
  **Caveat:** the build printed a warning that the generated ELF library still
  contains unobfuscated DWARF debugging information and suggested `--strip`.
  Obfuscation is therefore incomplete until this is checked against the current
  Flutter documentation. Do not claim full obfuscation. Crashlytics readability of obfuscated Dart stack traces: `TODO`
  (follow the Crashlytics docs for uploading Dart symbols if needed).
- **Status:** Fix applied

### SEC-003 - Hardcoded API base URL (M5, M1)
- **Evidence (before):** `lib/data/api_client.dart` contained the URL literal.
- **Impact:** environment change needs a code change. The value is configuration,
  not a secret, and compiled values are extractable.
- **Fix:** `lib/core/app_config.dart` reads `API_BASE_URL` from
  `--dart-define`; `buildApiClient` asserts HTTPS. Unit test checks the default.
- **Status:** Fix applied

### SEC-004 - Untrusted notification route (M4)
- **Evidence (before):** `routeFromMessage` returned any `route` string from FCM
  data, which was passed to `router.go`. Example: `/login` was accepted.
- **Impact:** crafted data can send the user to unintended screens.
- **Fix:** only `^/announcement/\d{1,9}$` is accepted, everything else falls back
  to `/`. Unit tests list rejected values.
- **Status:** Fix applied

### SEC-005 - Token store untestable, key typo (M9)
- **Evidence (before):** `refresh _token` key (with a space); tests used a fake
  class that never touched the real code.
- **Good practice found:** tokens are in `flutter_secure_storage`, not
  `SharedPreferences`.
- **Fix:** `TokenStore` is an interface with `SecureTokenStore`; key corrected;
  tests now cover login, failed login, restore and logout with the real
  `AuthNotifier`.
- **Note:** the old key name is no longer read, so a previously stored refresh
  token is ignored. Acceptable because authentication is a mock.
- **Status:** Fix applied

### SEC-006 - Notes database not encrypted (M9)
- **Evidence:** `note_local_db.dart` opens plain SQLite.
- **Decision:** accepted for now, see `risk-register.md`. `allowBackup=false`
  (SEC-001) reduces one exposure path.
- **Status:** Accepted

### SEC-007 - Mock authentication and debug-signed release (M3, M8)
- **Evidence:** `auth_repository.dart` simulates login; `build.gradle.kts` signs
  release with the debug key; the router guard only runs on the client.
- **Decision:** accepted for the beta, see `risk-register.md`.
- **Status:** Accepted

### SEC-008 - `google-services.json` in repository (M1)
- **Evidence:** file is tracked by Git.
- **Assessment:** Firebase client config is not a secret, but the API key
  should be restricted in Google Cloud Console. Restriction check: `TODO`.
- **Status:** Open

### SEC-009 - No dependency review in CI (M2)
- **Fix:** CI step `flutter pub outdated`.
- **Evidence:** `flutter pub get` reported 49 packages with newer versions that
  are incompatible with the current constraints (13 Des 2026), and the release
  build warned that firebase_analytics, firebase_core and firebase_crashlytics
  apply the Kotlin Gradle Plugin, which future Flutter versions may reject.
  Decisions on which packages to update: `TODO`.
- **Status:** Fix applied

## Verification checklist

| Check | Result |
|---|---|
| `dart format lib test` | 24 files, 0 changed |
| `flutter analyze --fatal-infos` | No issues found |
| `flutter test` | 9 tests passed |
| Release build with obfuscation | Built; DWARF warning noted in SEC-002 |
| Login, restart, notification tap on device | TODO |
| CI green | TODO |

## Penggunaan AI

- **Tool:** Claude (Anthropic).
- **What it was used for:** reading the source and Android configuration and
  proposing candidate findings and code changes.
- **Context shared:** project source files. No tokens, credentials or personal
  data were intentionally shared. `google-services.json` was read during
  the session; its API key is not reproduced here.
- **What I verified myself:** `TODO` (which findings were reproduced, which were
  false positives, which suggestions I rejected and why).
- **Limits:** the AI did not run the code. Every item marked "Fix applied" is
  unverified until the checklist above is filled in.
