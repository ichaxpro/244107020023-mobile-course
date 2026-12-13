# Week 15 - Secure Mobile Development

This folder holds my security review of Campus Notify. The app itself is still
in `06-week-6-authentication-security-fcm/campus_notify`, so the code changes
are there and only the documents and evidence are here.

The review covers the Android build only. The API and login are mocks, so I
could not check anything on a real backend. I tested only my own app on my own
phone, with fake accounts.

## What is in this folder

- `docs/threat-model.md` - assets, threats and the first risk estimate
- `docs/security-review.md` - the findings, what I changed, and what I checked
- `docs/risk-register.md` - risks I accepted or left open, and why
- `screenshots/` - the CI result

## What I changed

- Turned off app backup and cleartext traffic in the Android manifest, and added a network security config
- Release builds use `--obfuscate --split-debug-info`, locally and in CI
- Moved the API base URL to `--dart-define` and made the client require HTTPS
- Notification data can only open `/announcement/<number>` now, anything else goes to home
- Made `TokenStore` an interface, fixed a typo in the refresh token key, and replaced the fake auth tests with tests of the real code
- Added `flutter pub outdated` to the CI workflow

## What I could and could not confirm

Confirmed: the backup flag was present before and gone after (checked with
`adb shell dumpsys package`), format, analyze and all 9 tests pass, and CI is green.

Not confirmed: the cleartext setting on a device, a full manual run of the app
after the changes, and complete obfuscation. The build warned that debug
information was still left in the native library. Details are in
`docs/security-review.md`.

## Not done

Certificate pinning. The API domain is a placeholder, so there is nothing real
to pin. The reason is in the risk register.

## AI use

I used Claude to read the code and suggest findings and fixes. How I checked
that work is written at the end of `docs/security-review.md`.
