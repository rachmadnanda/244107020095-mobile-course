# Bukti Tangkapan Layar — Week 14

Semua gambar diambil dari perangkat uji (emulator Pixel 4, Android 15 / API 35)
yang menjalankan APK release `1.1.0+3` — build yang sama yang didistribusikan
lewat Firebase App Distribution (SHA-256
`3f077d28bc70775b93c763a44c42184f6a91f6d2f16846304a257050b52b2fec`).

Tidak ada gambar yang dibuat ulang, disunting, atau disimulasikan.

## Daftar

| Berkas | Isi |
| --- | --- |
| `01-pengaturan-beta.png` | Halaman Pengaturan dengan bagian **Umpan balik beta** |
| `02-nonfatal-terkirim.png` | Konfirmasi "Error non-fatal dikirim ke Crashlytics" |
| `03-dialog-umpan-balik.png` | Dialog umpan balik: 5 chip skor, tanpa kolom teks bebas |
| `04-umpan-balik-terkirim.png` | Setelah kirim: dialog tertutup, penilaian tercatat |

## Bukti non-gambar

Sebagian verifikasi lebih kuat dalam bentuk log daripada gambar, karena log
memuat nilai yang tidak terlihat di layar:

| Berkas | Isi |
| --- | --- |
| [`../docs/evidence/analytics-logcat.txt`](../docs/evidence/analytics-logcat.txt) | `name=beta_feedback_sent, params={rating=4, screen_name=settings}` dan `Network upload successful with code: 204` |
| [`../docs/evidence/crashlytics-logcat.txt`](../docs/evidence/crashlytics-logcat.txt) | `FATAL EXCEPTION` + `FirebaseCrashlyticsTestCrash` + request ke `crashlyticsreports-pa.googleapis.com` |

## Yang belum ada buktinya

Tangkapan layar **dashboard** Firebase (Crashlytics issue list dan Analytics
DebugView) belum diambil. Data mentah dari perangkat di atas menunjukkan
pengiriman berhasil, tetapi dashboard adalah bukti dari sisi console dan
sengaja tidak dibuat ulang secara manual.

Untuk melengkapinya, buka:

- Crashlytics: `https://console.firebase.google.com/project/week14-catatan-beta/crashlytics`
- Analytics DebugView: `https://console.firebase.google.com/project/week14-catatan-beta/analytics/debugview`
  (aktifkan dulu dengan
  `adb shell setprop debug.firebase.analytics.app com.example.u_14_week_14_deployment_monitoring`)

Keterbatasan ini juga dicatat di
[`../docs/release-report.md`](../docs/release-report.md) bagian 5.
