# Security Review - Campus Notify

I reviewed the source and Android configuration, then checked a few things on
my own build and phone. Status values: **Open**, **Fix applied** (code
changed, not checked yet), **Partly verified**, **Verified**, **Accepted**.

Only my own app was tested, with no real personal data. No tokens or API keys
are written in this document.

## Findings

### SEC-001 - Backup and cleartext not restricted (M8, M5)
- **Before:** `AndroidManifest.xml` had no `allowBackup`, `usesCleartextTraffic`
  or `networkSecurityConfig`. On the phone, the installed app showed this:

  ```
  adb shell dumpsys package com.example.campus_notify | findstr /i "flags"
  pkgFlags=[ HAS_CODE ALLOW_CLEAR_USER_DATA ALLOW_BACKUP ]
  ```
- **Impact:** app data can end up in backups, and there was no explicit
  HTTPS-only rule.
- **Fix:** `allowBackup="false"`, `usesCleartextTraffic="false"`, and
  `res/xml/network_security_config.xml` (no cleartext, system CAs only).
- **After:** same command on the new release APK:

  ```
  pkgFlags=[ HAS_CODE ALLOW_CLEAR_USER_DATA ]
  ```

  `ALLOW_BACKUP` is gone. This check does not show the cleartext setting.
- **Status:** Partly verified (backup only)

### SEC-002 - No obfuscation in release builds (M7)
- **Before:** `flutter build` was run without `--obfuscate`, locally and in CI.
- **Impact:** the release code is easier to read. Obfuscation is not encryption.
- **Fix:** `--obfuscate --split-debug-info=build/symbols` in CI. The symbols
  are uploaded as a separate artifact.
- **After:** the build with these flags succeeded (APK 46.5 MB) and installed
  on the phone. The build also warned that the native library still contains
  unobfuscated DWARF debug information and suggested `--strip`. I did not add
  that flag, so I do not claim the build is fully obfuscated.
- **Status:** Partly verified

### SEC-003 - Hardcoded API base URL (M5, M1)
- **Before:** `lib/data/api_client.dart` had the URL written in the code.
- **Impact:** changing environments meant changing code. The URL is
  configuration, not a secret, and anything compiled in can be extracted.
- **Fix:** `lib/core/app_config.dart` reads `API_BASE_URL` from `--dart-define`.
  `buildApiClient` asserts that the URL starts with `https://`.
- **After:** a unit test checks that the default URL uses HTTPS (passes).
- **Status:** Verified (default value only)

### SEC-004 - Untrusted notification route (M4)
- **Before:** `routeFromMessage` returned any `route` from the notification
  data, and it was passed straight to `router.go`. For example `/login` was accepted.
- **Impact:** crafted notification data could send the user to screens that
  were not meant to be opened that way.
- **Fix:** only `/announcement/<number>` is accepted. Everything else becomes `/`.
- **After:** unit tests check eight rejected values and the accepted forms (pass).
- **Status:** Verified (unit tests)

### SEC-005 - Token store not testable, key typo (M9)
- **Before:** the refresh key was written as `refresh _token` (with a space),
  and the old tests used a fake class that never ran the real code. Tokens
  were already kept in `flutter_secure_storage`, which is the right place.
- **Fix:** `TokenStore` is now an interface with `SecureTokenStore`. The key is
  fixed. New tests run the real `AuthNotifier` for restoring a session, login,
  failed login and logout.
- **Side effect:** the old key is no longer read, so an old refresh token is
  ignored. This does not matter because login is a mock.
- **After:** the tests pass.
- **Status:** Verified (unit tests, with an in-memory store)

### SEC-006 - Notes database not encrypted (M9)
- **Evidence:** `note_local_db.dart` opens a plain SQLite database.
- **Decision:** accepted for now, see `risk-register.md`. Turning off backup
  (SEC-001) closes one way to get the data.
- **Status:** Accepted

### SEC-007 - Mock login and debug-signed release (M3, M8)
- **Evidence:** `auth_repository.dart` fakes the login, `build.gradle.kts` signs
  the release build with the debug key, and the route guard only runs in the app.
- **Decision:** accepted for the beta only, see `risk-register.md`.
- **Status:** Accepted

### SEC-008 - `google-services.json` is in the repository (M1)
- **Evidence:** the file is tracked by Git.
- **Assessment:** Firebase client config is not a secret, but the API key
  should be restricted in Google Cloud Console. I have not checked that yet.
- **Status:** Open

### SEC-009 - No dependency check in CI (M2)
- **Fix:** CI now runs `flutter pub outdated`.
- **Evidence:** `flutter pub get` reported 49 packages with newer versions that
  do not fit the current constraints. The release build also warned that
  firebase_analytics, firebase_core and firebase_crashlytics apply the Kotlin
  Gradle Plugin, which future Flutter versions may stop supporting.
- **Status:** Fix applied (I have not decided which packages to update)

## Checks I ran

| Check | Result |
|---|---|
| `dart format lib test` | 24 files, 0 changed |
| `flutter analyze --fatal-infos` | No issues found |
| `flutter test` | 9 tests passed |
| Release build with obfuscation | Built, with the DWARF warning from SEC-002 |
| `dumpsys` before and after | `ALLOW_BACKUP` present before, gone after |
| CI | Passed, see below |

![CI result](../screenshots/image.png)

## Not checked

- Whether cleartext traffic is actually blocked on the phone.
- A full manual run of the app after the changes (login, restart, notification tap).
- Whether obfuscated Dart stack traces are readable in Crashlytics.

## AI use

I used Claude (Anthropic) to read the project, suggest the findings and write
the first version of the code changes and these documents. It had access to the
project source files only. I did not give it passwords or personal data, and
it read `google-services.json`, whose key is not copied here.

The AI did not run anything. I ran the commands myself: format, analyze, tests,
the release build, the install, the `dumpsys` checks before and after, and CI.
Findings I did not test myself (SEC-006 to SEC-008) come from reading the code
and are marked as accepted or open, not verified. I decided not to add
certificate pinning, because there is no real API to pin (see `risk-register.md`).
