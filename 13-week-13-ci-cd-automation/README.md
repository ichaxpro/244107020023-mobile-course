# CI/CD & Automation - Week 13

Dokumentasi implementasi pipeline **CI/CD (Continuous Integration / Continuous Delivery)** menggunakan **GitHub Actions** untuk project Flutter **Local Storage & Offline-First Notes** (`05-week-5-local-storage-offline-first/week5_offline_notes`).

## 1. Alur Pipeline CI/CD

Workflow aktif ditempatkan di root repository agar terdeteksi oleh GitHub Actions (`.github/workflows/flutter-ci.yml`), dan salinan referensinya disimpan di folder tugas ini (`13-week-13-ci-cd-automation/.github/workflows/flutter-ci.yml`).

```text
Push / PR ke main (atau workflow_dispatch)
   │
   ▼
Checkout & Setup Environment (Ubuntu, Java 17, Flutter stable + cache)
   │
   ▼
flutter pub get
   │
   ▼
dart format --output=none --set-exit-if-changed .
   │
   ▼
flutter analyze --fatal-infos
   │
   ▼
flutter test --coverage
   │
   ▼ (hanya jika seluruh pemeriksaan & test lulus)
flutter build apk --release & flutter build appbundle --release
   │
   ▼
Upload Artifacts (android-builds: APK + AAB, coverage-report: lcov.info)
```

## 2. Konfigurasi Workflow

File workflow: [`.github/workflows/flutter-ci.yml`](../../.github/workflows/flutter-ci.yml)

- **Trigger**:
  - `push` ke branch `main`
  - `pull_request` ke branch `main`
  - `workflow_dispatch` untuk eksekusi manual dari tab Actions
- **Keamanan & Permission Minimum**:
  - `permissions: contents: read` (prinsip *least privilege*; job CI hanya membaca kode dan mengunggah artefak build).
  - Pull request dari fork secara bawaan tidak memiliki akses ke GitHub Secrets repository.
- **Concurrency**:
  - `group: ${{ github.workflow }}-${{ github.ref }}` dengan `cancel-in-progress: true` untuk membatalkan run lama saat ada commit baru pada ref yang sama.
- **Monorepo Working Directory**:
  - `defaults.run.working-directory: 05-week-5-local-storage-offline-first/week5_offline_notes` agar seluruh perintah Flutter/Dart berjalan di direktori project Week 5.
- **Environment & Actions**:
  - `ubuntu-latest`, `actions/checkout@v7`, `actions/setup-java@v5` (Java 17 Temurin), `subosito/flutter-action@v2` (`channel: stable`, `flutter-version: '3.47.2'`, `cache: true`) — versi Flutter dipin agar konsisten dengan SDK lokal dan mencegah kegagalan `--fatal-infos` akibat perubahan deprecations pada versi terbaru (`3.50.1`).
- **Artefak (`actions/upload-artifact@v7`)**:
  - `android-builds` (`retention-days: 7`, `if-no-files-found: error`):
    - `build/app/outputs/flutter-apk/app-release.apk`
    - `build/app/outputs/bundle/release/app-release.aab`
  - `coverage-report` (`retention-days: 7`): `coverage/lcov.info`

## 3. Hasil Pemeriksaan Lokal

Sebelum workflow di-push ke GitHub, seluruh pemeriksaan dijalankan di lokal pada `05-week-5-local-storage-offline-first/week5_offline_notes`:

| Pemeriksaan | Perintah | Hasil |
| --- | --- | --- |
| Format Kode | `dart format --output=none --set-exit-if-changed lib test integration_test` | Lulus (`Formatted 13 files (0 changed)`) — sebelumnya 10 file dirapikan dengan `dart format` |
| Analisis Statis | `flutter analyze --fatal-infos` | Lulus (`No issues found!`) |
| Unit, Repo & Widget Test | `flutter test --coverage` | Lulus (`22/22 tests passed`, cakupan `164/259` baris / `63.32%`) |
| Build APK Release | `flutter build apk --release` | Lulus (`build\app\outputs\flutter-apk\app-release.apk`, `48.3MB`) |
| Build AAB Release | `flutter build appbundle --release` | Lulus (`build\app\outputs\bundle\release\app-release.aab`, `47.6MB`) |

## 4. Versioning, Secrets, dan Risiko Keamanan

### Versioning (`pubspec.yaml`)
- **Versi sebelumnya**: `1.0.0+1`
- **Versi saat ini**: `1.1.0+2` (`versionName: 1.1.0`, `versionCode / build number: 2`)
- **Versi berikutnya yang direncanakan**:
  - `1.1.1+3` untuk perbaikan bug kecil (*patch*) dan kenaikan build number berikutnya, atau `1.2.0+3` jika ada penambahan fitur baru (*minor*) yang kompatibel.
  - Penandaan rilis menggunakan Git tag `v1.1.0` hanya pada commit di `main` yang sudah berstatus hijau di GitHub Actions.

### Audit & Risiko Keamanan yang Masih Perlu Ditangani
1. **Release Signing Masih Memakai Debug Key**: Pada `android/app/build.gradle.kts`, `buildTypes.release` masih menggunakan `signingConfig = signingConfigs.getByName("debug")`. APK/AAB hasil CI cocok untuk instalasi dan uji internal, tetapi **tidak dapat** diunggah ke Google Play Store sebelum dikonfigurasi dengan keystore rilis produksi melalui GitHub Actions Secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) pada workflow rilis yang dibatasi.
2. **Application ID Default**: `applicationId` dan `namespace` masih bernilai `com.example.week5_offline_notes`. Sebelum rilis publik, identifier ini harus diubah ke domain unik aplikasi.
3. **Kerahasiaan & `--dart-define`**: Hasil pemindaian source code memastikan tidak ada password, token privat, atau file `.jks`/`.keystore` di dalam repository (`android/.gitignore` sudah mengecualikan `**/*.keystore` dan `**/*.jks`). Konfigurasi seperti URL API atau flag environment dapat diteruskan via `--dart-define`, dengan catatan nilai tersebut tetap dapat diekstrak dari biner aplikasi klien sehingga tidak boleh berisi secret privat.
4. **Cakupan Pengujian di CI**: `flutter test` pada runner Linux menguji unit test, repository SQLite (`sqflite_common_ffi`), dan widget test menggunakan stub provider. `integration_test/app_test.dart` belum dijalankan di emulator Android dalam pipeline ini sehingga pengujian pada perangkat/emulator nyata tetap diperlukan sebelum rilis.

## 5. Bukti Eksekusi Pipeline GitHub Actions

*(Lengkapi tabel dan tangkapan layar berikut setelah `git push` ke branch `main` dan run di tab **Actions** selesai)*

- **Branch / Trigger**: `main` (`push`)
- **Commit SHA**: `<isi commit SHA setelah push>`
- **URL Workflow Run**: `<isi URL GitHub Actions run>`
- **Status Artefak `android-builds`**: `<terunduh: app-release.apk & app-release.aab>`

### Screenshot Bukti
- Hasil pemeriksaan lokal: `screenshot/local_checks.png` *(opsional)*
- Halaman GitHub Actions run (seluruh step hijau): `screenshot/github_actions_run.png`
- Artefak `android-builds` (`app-release.apk` & `app-release.aab`): `screenshot/github_actions_artifacts.png`

## 6. Jawaban Refleksi

### 1. Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?
Saat pemeriksaan awal dilakukan secara lokal dengan standar CI yang sama (`dart format --output=none --set-exit-if-changed`), ditemukan **10 dari 13 file Dart** pada `lib/`, `test/`, dan `integration_test/` belum mengikuti standar format Dart. Selain ketidaksesuaian format, pipeline juga mampu menangkap lebih awal error sintaks atau lint (`flutter analyze --fatal-infos`), regresi logika pencarian maupun sinkronisasi SQLite (`flutter test --coverage`), serta kegagalan kompilasi Gradle/Android (`flutter build apk` dan `flutter build appbundle`) sebelum kode digabung ke branch utama.

### 2. Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?
Untuk menyelidiki kegagalan pipeline dengan cepat, informasi yang dibutuhkan meliputi:
- **Nama job dan step yang gagal** pada halaman run GitHub Actions (apakah gagal di tahap `pub get`, `dart format`, `flutter analyze`, `flutter test`, `build`, atau `upload-artifact`).
- **Log lengkap step dan exit code**, termasuk pesan compiler/Gradle, stack trace test, atau baris kode yang memicu lint.
- **Commit SHA, branch/PR, dan diff perubahan** yang memicu workflow untuk mengetahui file apa yang baru diubah.
- **Versi toolchain & lingkungan runner** (versi Flutter/Dart SDK, Java/Gradle, dan OS runner `ubuntu-latest`) serta file dependensi (`pubspec.lock`) untuk mereproduksi masalah secara lokal.

### 3. Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?
Walaupun pipeline CI/CD hijau dan menghasilkan APK/AAB, beberapa hal tetap memerlukan pemeriksaan dan persetujuan manual sebelum rilis ke pengguna:
- **Signing & Manajemen Keystore Produksi**: Memastikan aplikasi ditandatangani dengan release keystore resmi melalui secret yang terlindungi, bukan debug key.
- **Konfigurasi Identitas & Izin Aplikasi**: Meninjau `applicationId`, nama aplikasi (`android:label`), `versionName`/`versionCode`, serta izin pada `AndroidManifest.xml`.
- **Pengujian pada Perangkat Nyata / Emulator**: Menjalankan *smoke test* dan `integration_test` pada APK/AAB hasil build untuk memastikan SQLite, `SharedPreferences`, tampilan UI, dan skenario offline bekerja normal di perangkat fisik.
- **Persetujuan Rilis & Kebijakan Store**: Review final *changelog*, aset store, serta persetujuan manual sebelum distribusi ke Google Play Console (internal testing hingga produksi).
