# Week 14 — Deployment dan Monitoring

Melanjutkan aplikasi catatan **Week 13** (`../_13_week_13_ci_cd_automation/`).
Minggu ini tidak menambah fitur produk. Yang dikerjakan adalah **merilis beta
terbatas dan memantau hasilnya**: kandidat rilis bertanda tangan, distribusi ke
penguji, lalu Crashlytics dan Analytics untuk membaca sinyal setelah rilis.

> **Status verifikasi (3 Desember 2026):**
> versi `1.1.0+3` dari commit `1a57cf1` (tag `v1.1.0`) berhasil dibangun,
> ditandatangani dengan upload keystore, dan didistribusikan lewat Firebase App
> Distribution (release `2j7gfhul2oojg`). Telemetri terverifikasi dari
> perangkat: event `beta_feedback_sent` diterima server (HTTP 204) dan
> Crashlytics menerima laporan crash (`app: activated`).
> CI hijau pada commit `129be10` (run `47053843507`).
> Detail: [`docs/release-report.md`](docs/release-report.md).

## Pemetaan 6 halaman modul

| # | Halaman modul | Yang dikerjakan di project ini | Bukti |
| --- | --- | --- | --- |
| 1 | Dari CI ke rilis beta | Commit kandidat → cek → naikkan build → AAB → distribusi → kumpulkan sinyal | [`docs/release-report.md`](docs/release-report.md) bagian 2 |
| 2 | Track pengujian | Firebase App Distribution (pengganti Internal testing, tanpa akses Play Console) | bagian 3 |
| 3 | Versioning dan build | `1.1.0+3`, tag `v1.1.0`, APK/AAB + SHA-256 | bagian 2 |
| 4 | Distribusi dan uji perangkat | Terpasang di emulator Pixel 4 / Android 15, 8 skenario uji | bagian 4 |
| 5 | Crashlytics + Analytics | `beta_feedback_sent`, dua error handler, aksi uji terkunci flag | bagian 5, [`docs/telemetry.md`](docs/telemetry.md) |
| 6 | Triage, keputusan, AI | Temuan, dampak, keputusan "lanjut terbatas", catatan AI | bagian 6–8, [`docs/ai-usage.md`](docs/ai-usage.md) |

## Yang berubah dari Week 13

| Perubahan | Alasan |
| --- | --- |
| `version: 1.0.1+2` → **`1.1.0+3`** | Ada penambahan telemetri; build number naik untuk unggahan baru |
| Firebase (`firebase_core`, `firebase_crashlytics`, `firebase_analytics`) | Monitoring rilis |
| `lib/core/telemetry/` | Antarmuka `Telemetry` + implementasi Firebase + `NoopTelemetry` untuk test |
| Dialog **Umpan balik beta** di Pengaturan | Satu-satunya sumber event Analytics |
| `FlutterError.onError` + `PlatformDispatcher.onError` | Tangkap crash fatal, bukan hanya error yang tertangkap `try` |
| Izin `INTERNET` di manifest **utama** | Sebelumnya hanya di manifest debug → release tidak bisa kirim telemetri |
| Signing release dari `key.properties` + fallback debug | Build lokal bertanda tangan benar; CI tetap bisa membangun artefak |
| CI: langkah `sha256sum` | Hash artefak tercatat di ringkasan run |

## Struktur telemetri

```
lib/core/telemetry/
├── telemetry.dart              # antarmuka Telemetry + NoopTelemetry
├── firebase_telemetry.dart     # implementasi Analytics (event terkontrol)
└── telemetry_providers.dart    # wiring Riverpod, ditimpa fake saat test

lib/core/dev/crash_test_service.dart   # aksi uji non-fatal & fatal
lib/features/settings/presentation/widgets/beta_feedback_dialog.dart
```

Alasannya antarmuka, bukan panggilan `FirebaseAnalytics` langsung di widget:
supaya test bisa memverifikasi **isi event** tanpa menyentuh Firebase, dan
supaya hanya aksi yang sudah ditinjau yang bisa dicatat.

## Telemetri yang dikirim

| Event | Parameter | Tidak pernah dikirim |
| --- | --- | --- |
| `beta_feedback_sent` | `screen_name=settings`, `rating` 1–5 | teks bebas, email, isi catatan, API key, token |

Katalog lengkap + alasannya: [`docs/telemetry.md`](docs/telemetry.md).

## Menguji monitoring

Aksi uji crash **tidak** ada di build yang dibagikan ke penguji. Untuk
mengaktifkannya, build ulang dengan flag:

```bash
flutter build apk --release --dart-define=ENABLE_CRASH_TEST=true
```

Lalu buka **Pengaturan → Uji monitoring (build uji)**:

| Aksi | Yang diharapkan |
| --- | --- |
| Kirim error non-fatal uji | Pesan konfirmasi; issue baru di Crashlytics |
| Picu crash fatal uji | Aplikasi berhenti; laporan terkirim setelah dibuka lagi |

Build tanpa flag tersebut tidak punya blok menu ini — sudah diperiksa dengan
`uiautomator dump` pada APK yang didistribusikan.

## Build dan distribusi

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test

flutter build apk --release
flutter build appbundle --release

firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
  --app 1:545816378719:android:eafd7f0d45223b7e3b0aea \
  --project week14-catatan-beta \
  --testers <email-tester>
```

## Signing

`android/key.properties` dan `android/app/upload-keystore.jks` **tidak**
di-commit (sudah diverifikasi dengan `git check-ignore -v`).

Bila `key.properties` tidak ada — misalnya di runner CI — Gradle memakai debug
key agar pipeline tetap menghasilkan artefak. APK dari CI karena itu **tidak**
dapat dipakai untuk memperbarui build yang ditandatangani keystore rilis.

## Bukti

- [`docs/release-report.md`](docs/release-report.md) — laporan rilis lengkap
- [`docs/telemetry.md`](docs/telemetry.md) — katalog event dan batas privasi
- [`docs/ai-usage.md`](docs/ai-usage.md) — penggunaan AI + verifikasinya
- [`docs/evidence/`](docs/evidence/) — log `logcat` mentah (Analytics, Crashlytics)
- [`screenshots/`](screenshots/README.md) — tangkapan layar perangkat

## Refleksi

**Bukti apa yang diperlukan sebelum memperluas distribusi beta?**
Crash-free sessions ≥ 99% pada minimal satu perangkat fisik selama 24 jam, nol
crash berulang di alur utama, dan uji upgrade dari versi sebelumnya tanpa
kehilangan data. Angka agregat saja tidak cukup — perlu reproduksi.

**Bagaimana memutuskan menahan atau melanjutkan rilis?**
Berdasarkan dampak ke alur utama, bukan jumlah laporan. Satu crash pada alur
simpan catatan lebih berat daripada sepuluh crash kosmetik. Keputusan Week 14:
lanjut ke penguji terbatas, tahan perluasan ke pengguna umum.

**Data apa yang tidak perlu dikirim ke layanan monitoring?**
Isi catatan, email, nama, token, API key, dan pengenal perangkat. Yang dikirim
hanya yang bisa mengubah keputusan rilis: versi, perangkat, stack trace, dan
skor umpan balik.
