# Laporan Kandidat Rilis — Campus Notify

> Status laporan: draf. Bukti Firebase, distribusi beta, dan pengujian perangkat harus diisi setelah benar-benar dilakukan. Jangan mengklaim hasil eksternal yang belum diverifikasi.

## Identitas Rilis

| Item | Status |
| --- | --- |
| Aplikasi | Campus Notify — `06-week-6-authentication-security-fcm/campus_notify` |
| Versi | `1.0.0+3` (version name `1.0.0`, Android version code `3`) |
| Kandidat commit/tag | Belum dibuat. Perubahan masih perlu di-commit; buat tag hanya pada commit yang lolos semua quality gate. |
| AAB | Berhasil dibuat di `06-week-6-authentication-security-fcm/campus_notify/build/app/outputs/bundle/release/app-release.aab` (47.8 MB). Artefak berada di direktori build yang di-ignore; jangan commit atau unggah ke repository publik. |
| Penandatanganan | Build konfigurasi Android saat ini memakai debug signing. Gunakan hanya untuk pengujian lokal/Firebase App Distribution; siapkan release keystore yang dikelola aman sebelum mengunggah ke Play Console. |
| Konfigurasi Firebase | Konfigurasi Android Firebase yang telah ada di proyek dipakai. Pastikan project Firebase tersebut khusus staging/testing sebelum pengiriman telemetry; identitas/lingkungannya belum diverifikasi dalam laporan ini. |

### Quality gate lokal

> Hasil pada tabel di bawah berasal dari build `1.0.0+2`, termasuk AAB di atas. Setelah perubahan untuk `1.0.0+3`, semua pemeriksaan dan build **belum diulang**.

Jalankan dari folder `06-week-6-authentication-security-fcm/campus_notify` dan catat hasil serta waktu eksekusi:

| Pemeriksaan | Hasil |
| --- | --- |
| `flutter pub get` | Lulus; Firebase Analytics dan Crashlytics terpasang. |
| `dart format --output=none --set-exit-if-changed lib test` | Lulus setelah formatting source dan test Dart. |
| `flutter analyze --fatal-infos` | Lulus: `No issues found!`. |
| `flutter test` | Lulus: 5 test. |
| `flutter build appbundle --release` | Lulus: AAB 47.8 MB. |
| CI GitHub Actions | Workflow diarahkan ke aplikasi Week 6; status run harus diverifikasi pada GitHub Actions. |

Pemeriksaan format dibatasi ke source dan test Dart karena pemanggilan formatter pada seluruh direktori (`.`) lokal tersandung path artefak lama yang hilang di bawah `build/`. CI memeriksa `lib` dan `test` pada checkout bersih.

## Distribusi Beta dan Pengujian Perangkat

- **Layanan distribusi:** Belum dipilih/dijalankan. Pilih Google Play Console Internal Testing jika tersedia; jika tidak, Firebase App Distribution dapat menerima APK. Distribusi AAB melalui Firebase App Distribution memerlukan integrasi Play Console.
- **Bukti instalasi:** Belum tersedia. Tambahkan tautan atau nama file screenshot setelah aplikasi terpasang dan alur utama diuji.
- **Perangkat/OS:** Belum diuji. Catat model perangkat, versi Android, dan build number yang terpasang.
- **Hasil smoke test:** Belum diuji. Catat hasil membuka aplikasi, login, halaman Home, serta alur pengumuman/notifikasi yang relevan.

## Verifikasi Telemetry

| Jenis | Nama | Data yang dicatat |
| --- | --- | --- |
| Analytics | `home_screen_viewed` | `screen_name: home`; dikirim ketika halaman Home dibuka. Tidak menyertakan email, token FCM, atau ID pengguna. |
| Crashlytics | Fatal Flutter/platform errors | Error dan stack trace untuk triage. |
| Crashlytics | Non-fatal debug test | Tombol debug **Send non-fatal test error** merekam error sintetis; tombol tampil pada build debug atau build uji dengan `--dart-define=TELEMETRY_TEST=true`. |

- **Bukti Analytics:** Belum ada. Lampirkan screenshot Firebase Analytics setelah event terlihat; sensor informasi sensitif.
- **Bukti Crashlytics:** Belum ada. Lampirkan screenshot issue/error sintetis dan stack trace setelah data diterima.
- **Versi/perangkat pada dashboard:** Belum diverifikasi. Pastikan dashboard menunjukkan build `1.0.0+3` dan perangkat uji yang benar.
- **Retensi privasi:** Jangan mencatat payload notifikasi, alamat email, token FCM, access token, atau identifier pribadi ke event/Crashlytics. Hindari menambahkan data tersebut ke custom keys atau log.

## Temuan, Triage, dan Keputusan Rilis

### Temuan dari tinjauan kode

- **Temuan:** halaman Login hanya berisi placeholder tanpa form, sementara router mengarahkan pengguna yang belum login ke halaman tersebut.
- **Reproduksi (disimpulkan dari kode, belum diuji di perangkat):** instal baru, buka aplikasi, tidak ada cara masuk ke Home.
- **Dampak:** alur utama terblokir; event `home_screen_viewed` dan tombol uji Crashlytics tidak terjangkau.
- **Perbaikan di `1.0.0+3`:** menambah form login dan memulihkan sesi tersimpan sebelum aplikasi tampil. Login masih memakai autentikasi simulasi (mock).
- **Status verifikasi:** menunggu analyze, test, build, dan uji perangkat.

### Catatan uji

| Langkah reproduksi | Expected | Actual | Dampak/status |
| --- | --- | --- | --- |
| Belum ada hasil perangkat yang dicatat. Uji login, Home, notifikasi, event Analytics, dan tombol error non-fatal debug pada perangkat staging. | Alur utama berjalan; event dan laporan uji tampil di Firebase tanpa data pribadi. | Belum diverifikasi. | Belum dapat ditriase. |

### Keputusan

**Tahan** distribusi lebih luas sampai quality gate lokal dan CI hijau, konfigurasi Firebase dipastikan staging/testing, build terpasang di perangkat uji, serta event dan laporan Crashlytics terlihat pada dashboard. Pemilik verifikasi: pemelihara proyek. Langkah berikutnya: lengkapi bukti di atas, triage setiap temuan, lalu buat commit dan tag kandidat rilis hanya setelah syarat terpenuhi.

## Penggunaan AI

Contoh sintetis untuk uji debug (bukan log perangkat yang telah diamati):

```text
StateError: Manual non-fatal Crashlytics verification
reason: Debug-only telemetry verification
```

Hipotesis/saran AI: jika error ini tidak terlihat di dashboard, cek bahwa aplikasi Android menginisialisasi Firebase, plugin Crashlytics Gradle terpasang, collection tidak dinonaktifkan, perangkat online, dan berikan waktu untuk pengiriman laporan. Verifikasi yang dapat dilakukan di repository: tinjau inisialisasi Firebase dan handler, jalankan analyzer/test/build, lalu tekan tombol uji pada build debug. **Status verifikasi dashboard masih tertunda**; jangan menyimpulkan telemetry berhasil sampai issue benar-benar muncul di Firebase.

### Bantuan AI pada perbaikan 1.0.0+3

Claude (Anthropic) membaca source code, menemukan masalah halaman Login, lalu menulis perubahan pada `login_page.dart`, `main.dart`, `home_page.dart`, dan `pubspec.yaml`. Tidak ada log perangkat yang dianalisis. Cara verifikasi: tinjau diff, jalankan analyze dan test, lalu uji di perangkat. **Belum diverifikasi.**

## Refleksi

1. **Bukti apa yang diperlukan sebelum memperluas distribusi beta?** Quality gate dan CI hijau untuk commit yang sama, artefak rilis dengan versi yang jelas, smoke test pada perangkat dan OS sasaran, bukti instalasi, event Analytics dan laporan Crashlytics yang teramati, serta hasil triage tanpa blocker.
2. **Bagaimana memutuskan menahan atau melanjutkan rilis?** Tahan jika ada kegagalan quality gate, crash pada alur utama, temuan privasi/keamanan, konfigurasi Firebase bukan staging, atau bukti telemetry/perangkat belum cukup. Lanjut bertahap setelah blocker diperbaiki dan bukti pengujian dapat ditelusuri ke commit/build yang sama.
3. **Data apa yang tidak perlu dikirim ke layanan monitoring?** Email, password, token FCM/access token, ID pengguna/perangkat yang dapat mengidentifikasi seseorang, isi pesan/pengumuman, serta URL atau payload privat. Kirim hanya event dan parameter minimum yang dibutuhkan untuk memahami penggunaan dan kegagalan.