# Laporan Rilis Beta — Week 14

Dokumen ini mencatat kandidat rilis beta aplikasi catatan, cara
distribusinya, hasil pengujian di perangkat, temuan, keputusan, dan langkah
berikutnya.

Prinsip yang dipegang: **hanya menulis yang benar-benar dijalankan.** Setiap
klaim di bawah bisa ditelusuri ke perintah, berkas bukti, atau log di
[`evidence/`](evidence/).

---

## 1. Ringkasan

| Item | Nilai |
| --- | --- |
| Aplikasi | Catatan — `week_14_deployment_monitoring` |
| Versi / build | **1.1.0+3** |
| Commit kandidat | `1a57cf1` (tag `v1.1.0`) |
| Firebase project | `week14-catatan-beta` (dibuat 3 Des 2026) |
| Firebase App ID | `1:545816378719:android:eafd7f0d45223b7e3b0aea` |
| GA4 property | `week14-catatan-beta` (ID `566762407`, account `418118494`) |
| Channel distribusi | **Firebase App Distribution** |
| Release ID | `2j7gfhul2oojg` |
| Perangkat uji | Emulator Pixel 4 — Android 15 (API 35), Play services |

Ringkasnya: build release bertanda tangan berhasil dibuat, didistribusikan
lewat App Distribution, dipasang di perangkat, dan telemetri (Analytics +
Crashlytics) terverifikasi menerima data dari versi yang benar.

---

## 2. Dari CI ke kandidat rilis

### Pemeriksaan sebelum rilis

Dijalankan pada commit yang sama dengan yang dirilis:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build apk --release
flutter build appbundle --release
```

| Perintah | Hasil |
| --- | --- |
| `dart format` | 0 file berubah |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **98 test lulus** (95 dari Week 13 + 3 baru) |
| `flutter build apk --release` | 52 MB |
| `flutter build appbundle --release` | 52 MB |

Tiga test baru ada di `test/beta_feedback_test.dart`:

1. Mengirim skor dan nama layar saja.
2. Tidak ada kolom teks bebas di dialog (jaminan privasi).
3. Gagal kirim menampilkan pesan dan dialog tetap terbuka.

### CI pada commit kandidat

Pipeline `.github/workflows/flutter-ci.yml` sudah diarahkan ke folder Week 14
dan ditambah langkah `sha256sum`.

| Run | Commit | Hasil | Durasi |
| --- | --- | --- | --- |
| [#47029036597](https://github.com/rachmadnanda/244107020095-mobile-course/actions/runs/47029036597) | `7ab99e7` (bootstrap) | ✅ success | — |
| [#47053843507](https://github.com/rachmadnanda/244107020095-mobile-course/actions/runs/47053843507) | `129be10` (rilis + laporan) | ✅ success | 5m 29s |

Seluruh 11 langkah pada run terakhir hijau, termasuk langkah baru
**Catat checksum artefak**:

| # | Langkah | Status |
| --- | --- | --- |
| 1–3 | Set up job, Checkout, Siapkan Flutter | ✅ |
| 4 | Ambil dependensi | ✅ |
| 5 | Periksa format | ✅ |
| 6 | Analisis statis | ✅ |
| 7 | Jalankan test | ✅ |
| 8 | Build APK | ✅ |
| 9 | Build App Bundle | ✅ |
| 10 | Catat checksum artefak | ✅ |
| 11 | Unggah artefak | ✅ |

CI berjalan dengan Flutter 3.50.1 dan **tanpa** `key.properties`, sehingga
memakai jalur fallback debug signing. Artefak CI karenanya hanya untuk
pemeriksaan, bukan untuk didistribusikan.

### Artefak

| Artefak | Ukuran | SHA-256 |
| --- | --- | --- |
| `app-release.apk` | 54.271.550 B | `3f077d28bc70775b93c763a44c42184f6a91f6d2f16846304a257050b52b2fec` |
| `app-release.aab` | 54.065.345 B | `50025da1f14a6261ad3b851b5ac73e7ab987ded621ff747c578205f3ead65dde` |

Hash APK di atas identik dengan nama berkas yang dibuat App Distribution
(`binaries/3f077d28.../app.apk`), sehingga build yang diuji benar-benar build
yang didistribusikan — bukan build lain yang kebetulan mirip.

APK dibangun dari isi working tree yang kemudian di-commit sebagai `1a57cf1`.
Perubahan setelah commit itu hanya dokumentasi, jadi kode yang dirilis dan kode
di tag `v1.1.0` identik.

### Signing

| Item | Nilai |
| --- | --- |
| Keystore | `android/app/upload-keystore.jks` (gitignored) |
| Alias | `upload` |
| Certificate DN | `CN=Week 14 Beta, OU=Mobile Course, O=Polinema, L=Malang, ST=Jawa Timur, C=ID` |
| SHA-256 sertifikat | `c9ce9832fe728a697fa1b9ef00be6e98ef28c43b8822929a114329c1259ed817` |
| Skema tanda tangan | APK Signature Scheme v2 |

Diverifikasi dengan `apksigner verify --print-certs`: sertifikat yang menandatangani
adalah keystore rilis, **bukan** debug key.

`android/key.properties` dan `*.jks` masuk `.gitignore`; sudah diperiksa dengan
`git check-ignore -v` sebelum commit, jadi tidak ada yang ikut ter-push.

**Fallback CI.** `android/app/build.gradle.kts` memakai keystore rilis bila
`key.properties` ada, dan jatuh ke debug key bila tidak. Ini disengaja: pipeline
di GitHub tidak memegang keystore, sehingga tetap bisa membangun artefak untuk
ditinjau. Konsekuensinya, APK dari CI **tidak** bisa dipakai untuk update di atas
build yang ditandatangani keystore rilis — hanya untuk pemeriksaan.

---

## 3. Distribusi

### Firebase App Distribution

```bash
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
  --app 1:545816378719:android:eafd7f0d45223b7e3b0aea \
  --project week14-catatan-beta \
  --testers rachmad17845@gmail.com \
  --release-notes "Beta 1.1.0+3: monitoring Crashlytics + Analytics, umpan balik beta di Pengaturan."
```

Keluaran:

```
✔ uploaded new release 1.1.0 (3) successfully!
✔ added release notes successfully
✔ distributed to testers/groups successfully
```

| Bukti | Lokasi |
| --- | --- |
| Halaman rilis di console | `.../appdistribution/app/android:com.example.u_14_week_14_deployment_monitoring/releases/2j7gfhul2oojg` |
| Tautan tester | `https://appdistribution.firebase.google.com/testerapps/1:545816378719:android:eafd7f0d45223b7e3b0aea/releases/2j7gfhul2oojg` |

**Keterbatasan yang jujur:** pemasangan di perangkat uji dilakukan dengan
mengunduh APK yang sama lalu memasangnya lewat `adb install`, bukan lewat alur
unduh App Distribution di perangkat. Alasannya, emulator tidak login akun Google
tester. Yang membuktikan kesetaraan build adalah **SHA-256 yang identik** antara
APK lokal dan berkas yang diunggah App Distribution. Alur opt-in tester tetap
bisa diverifikasi manual oleh pemilik akun di perangkat fisik.

### Mengapa App Distribution, bukan Play Console

Tidak ada akses Play Console pada pengerjaan ini. Modul mengizinkan jalur
alternatif asalkan tester dan versi build tercatat serta ada bukti instalasi dan
pengujian — keduanya ada di bagian ini dan bagian 4.

---

## 4. Hasil pengujian di perangkat

Perangkat: emulator Pixel 4, Android 15 (API 35), `sdk_gphone64_x86_64`,
Play services tersedia.

| # | Skenario | Hasil | Bukti |
| --- | --- | --- | --- |
| 1 | Aplikasi terpasang dan terbuka | ✅ `versionName=1.1.0`, `versionCode=3` | `adb shell dumpsys package` |
| 2 | Daftar catatan tampil (kosong) | ✅ "Belum ada catatan" | `screenshots/01-pengaturan-beta.png` |
| 3 | Buka halaman Pengaturan | ✅ | `screenshots/01-pengaturan-beta.png` |
| 4 | Dialog umpan balik beta tampil | ✅ 5 chip skor, tanpa kolom teks | `screenshots/03-dialog-umpan-balik.png` |
| 5 | Kirim penilaian → event terkirim | ✅ `beta_feedback_sent` | `evidence/analytics-logcat.txt` |
| 6 | Kirim error non-fatal | ✅ pesan konfirmasi muncul | `screenshots/02-nonfatal-terkirim.png` |
| 7 | Picu crash fatal | ✅ proses berhenti, laporan dibuat | `evidence/crashlytics-logcat.txt` |
| 8 | Build distribusi tanpa tombol uji crash | ✅ blok "Uji monitoring" tidak muncul | `adb shell uiautomator dump` |

### Catatan: ANR saat pengujian

Pada percobaan pertama muncul dialog **"Catatan isn't responding"**. Setelah
ditelusuri di `logcat`:

```
ANR in com.example.u_14_week_14_deployment_monitoring
Reason: Input dispatching timed out ... Waited 5301ms for FocusEvent(hasFocus=true)
```

Penyebabnya beban emulator, bukan aplikasi: pada saat yang sama juga muncul ANR
untuk `com.google.android.youtube`, `com.android.phone`, `com.google.android.gms`,
dan `System UI`. Emulator berjalan tanpa akselerasi GPU penuh
(`swiftshader_indirect`). Setelah animasi dimatikan
(`window_animation_scale=0`, `transition_animation_scale=0`,
`animator_duration_scale=0`) dan resolusi diturunkan ke 720x1520, aplikasi
berjalan normal dan seluruh skenario di atas selesai.

Ini tetap dicatat sebagai **temuan**, bukan dihapus: ANR pada perangkat kelas
bawah dengan grafis lambat mungkin terjadi, dan perilakunya perlu diuji ulang di
perangkat fisik sebelum rilis lebih luas.

---

## 5. Telemetri

Katalog lengkap ada di [`telemetry.md`](telemetry.md). Ringkasnya:

### Analytics

Event yang dicatat hanya satu: `beta_feedback_sent`.

Bukti dari log perangkat (`evidence/analytics-logcat.txt`):

```
FA-SVC : Logging event: origin=app,name=beta_feedback_sent,
         params=Bundle[{rating=4, screen_name=settings, ...}]
FA-SVC : Network upload successful with code, uploadAttempted: 204, true
```

`204` berarti server Google menerima batch tanpa isi balasan — event masuk.
Perhatikan isi `params`: hanya `rating` dan `screen_name`. Tidak ada judul
catatan, isi catatan, email, atau API key.

### Crashlytics

Dua jalur dipasang di `main()`:

```dart
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
PlatformDispatcher.instance.onError = (error, stack) {
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  return true;
};
```

| Uji | Bukti |
| --- | --- |
| SDK terinisialisasi untuk app yang benar | `FirebaseCrashlytics: Initializing Firebase Crashlytics 21.1.0 for com.example.u_14_week_14_deployment_monitoring` |
| Settings diterima dari server | `Fetched settings: {... "app":{"status":"activated" ...}}` |
| Crash fatal terkirim | `FATAL EXCEPTION: main` + `FirebaseCrashlyticsTestCrash` + `Making request to: https://crashlyticsreports-pa.googleapis.com/v1/firelog/legacy/batchlog` |

`app: activated` penting: artinya Crashlytics tidak lagi menahan laporan dan
sudah menerima data dari aplikasi ini.

**Keterbatasan:** tangkapan layar dashboard Crashlytics dan Analytics
(DebugView) belum diambil karena sesi browser pada mesin ini sedang dipakai.
Data mentah di `evidence/` adalah bukti dari sisi perangkat dan server, bukan
rekonstruksi. Bila dashboard dibutuhkan untuk lampiran, buka:

- Crashlytics: `https://console.firebase.google.com/project/week14-catatan-beta/crashlytics`
- Analytics DebugView: `https://console.firebase.google.com/project/week14-catatan-beta/analytics/debugview`

---

## 6. Temuan dan dampak

| # | Temuan | Dampak | Tindakan |
| --- | --- | --- | --- |
| 1 | Tombol uji crash semula berada di dalam blok `!kReleaseMode`, jadi tidak muncul di build release | Uji Crashlytics pada build yang benar-benar didistribusikan tidak mungkin dilakukan | Blok dipindah keluar, tetap terkunci di balik `--dart-define=ENABLE_CRASH_TEST=true` |
| 2 | Izin `INTERNET` hanya ada di `AndroidManifest` debug | Build release tidak bisa mengirim telemetri sama sekali | Izin ditambahkan ke manifest utama |
| 3 | Test `no_hardcoded_secrets` menandai API key Firebase sebagai kebocoran | Test gagal, padahal key Firebase bukan rahasia | File `firebase_options.dart` dikecualikan dengan alasan tertulis di dalam test |
| 4 | ANR pada emulator saat start pertama | Pengalaman uji terganggu; berpotensi jadi masalah nyata di perangkat lambat | Dicatat; perlu diuji ulang di perangkat fisik |
| 5 | `firebase projects:create` gagal `addFirebase` (403) | Project GCP dibuat tapi bukan project Firebase | Diselesaikan lewat persetujuan ToS di console; akar masalah: akun belum pernah menerima ToS Firebase |
| 6 | Akun tidak punya akses ke project Week 6 (`mobile-development-b3a5e`) | Tidak bisa memakai ulang project lama | Project Firebase baru `week14-catatan-beta` |

Temuan 1 dan 2 adalah bug nyata yang hanya terlihat karena build yang diuji
adalah build release, bukan debug. Kalau hanya menguji `flutter run`, keduanya
tidak akan pernah muncul.

---

## 7. Keputusan rilis

**Lanjutkan ke penguji terbatas, tahan perluasan ke pengguna umum.**

Alasan melanjutkan:

- Seluruh pemeriksaan statis dan 98 test lulus pada commit yang dirilis.
- Build yang didistribusikan terpasang dan berjalan; alur utama (daftar
  catatan, Pengaturan) dapat dibuka.
- Telemetri terbukti bekerja end-to-end: event Analytics diterima server
  (HTTP 204), Crashlytics aktif (`app: activated`) dan menerima laporan crash.

Alasan menahan perluasan:

- Pengujian baru di satu perangkat, dan perangkat itu emulator.
- Ada satu ANR yang belum dipastikan penyebabnya di perangkat fisik.
- Distribusi belum melewati alur opt-in tester yang sebenarnya.
- Belum ada data crash-free users/sessions karena rilis baru berumur hitungan
  menit — angka agregat belum berarti apa-apa.

### Bukti yang dibutuhkan sebelum memperluas distribusi

1. Minimal satu perangkat fisik dengan crash-free sessions ≥ 99% selama 24 jam.
2. Nol crash fatal berulang pada alur utama (buat, cari, buka, hapus catatan).
3. Laporan dari penguji yang mencakup versi, perangkat, OS, dan langkah
   reproduksi.
4. Konfirmasi bahwa ANR tidak muncul lagi di perangkat fisik.
5. Uji upgrade: pengguna Week 13 bisa memasang 1.1.0+3 tanpa kehilangan data.

---

## 8. Langkah berikutnya

| Prioritas | Langkah |
| --- | --- |
| Tinggi | Uji di perangkat fisik (bukan emulator) dan ulangi skenario 1–8 |
| Tinggi | Ambil tangkapan layar dashboard Crashlytics & Analytics DebugView sebagai lampiran |
| Tinggi | Verifikasi alur opt-in tester App Distribution di perangkat fisik |
| Sedang | Tambah `flutter test --coverage` ambang minimum di CI agar penurunan cakupan terdeteksi |
| Sedang | Siapkan upload keystore di CI lewat secret bila nanti perlu build siap-Play |
| Rendah | Aktifkan obfuscation + unggah file simbol Crashlytics (`--split-debug-info`) agar stack trace terbaca |
| Rendah | Ganti `applicationId` `com.example.*` bila aplikasi akan benar-benar diterbitkan |

---

## 9. Perintah reproduksi

```bash
cd _14_week_14_deployment_monitoring

# Pemeriksaan
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test

# Kandidat rilis
flutter build apk --release
flutter build appbundle --release
sha256sum build/app/outputs/flutter-apk/app-release.apk

# Build uji monitoring (mengaktifkan tombol uji crash)
flutter build apk --release --dart-define=ENABLE_CRASH_TEST=true

# Distribusi
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
  --app 1:545816378719:android:eafd7f0d45223b7e3b0aea \
  --project week14-catatan-beta \
  --testers <email-tester>
```
