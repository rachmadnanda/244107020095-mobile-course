# Katalog Telemetri — Week 14

Dokumen ini mencatat **apa yang dikirim** ke Firebase Analytics dan
Crashlytics, dan yang lebih penting: **apa yang tidak pernah dikirim**.

Prinsipnya: telemetri dipakai untuk menilai rilis, bukan untuk mengumpulkan
data pengguna. Setiap event harus bisa dijelaskan gunanya untuk keputusan
rilis.

## Event Analytics

| Nama event | Kapan dikirim | Parameter | Batasan |
| --- | --- | --- | --- |
| `beta_feedback_sent` | Penguji menekan **Kirim** pada dialog *Umpan balik beta* di halaman Pengaturan | `screen_name` = `settings`, `rating` = bilangan 1–5 | Tidak ada teks bebas, email, ID pengguna, isi catatan, atau API key |

Implementasi: `lib/core/telemetry/firebase_telemetry.dart`.
Dialog: `lib/features/settings/presentation/widgets/beta_feedback_dialog.dart`.

### Mengapa hanya skor?

Skor 1–5 cukup untuk menjawab pertanyaan rilis: *apakah penguji merasa versi
ini layak dilanjutkan?* Kolom teks bebas akan mengundang data pribadi masuk
tanpa disadari, dan tidak bisa disamarkan secara otomatis. Bila penguji ingin
menjelaskan masalah, jalur yang benar adalah laporan terstruktur (versi,
perangkat, langkah reproduksi), bukan event Analytics.

## Yang tidak pernah dikirim

| Data | Alasan |
| --- | --- |
| Judul dan isi catatan | Isi pribadi pengguna; tidak relevan untuk keputusan rilis |
| Email, nama, nomor telepon | Pengenal pribadi |
| API key Gemini | Kredensial; disimpan di secure storage dan tidak pernah keluar perangkat |
| Token FCM / ID perangkat | Kredensial dan pengenal |
| Lokasi, kontak, riwayat pencarian | Tidak diperlukan untuk menilai stabilitas rilis |

## Crashlytics

Yang dikirim hanya laporan crash: stack trace, tipe error, versi aplikasi
(`1.1.0+3`), versi OS, dan model perangkat. Pesan error yang dibuat aplikasi
sendiri sengaja tidak memuat data pengguna.

Dua jalur penangkapan dipasang di `main()`:

```dart
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
PlatformDispatcher.instance.onError = (error, stack) {
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  return true;
};
```

## Uji telemetri

Aksi uji hanya muncul bila build dibuat dengan flag khusus:

```bash
flutter build apk --release --dart-define=ENABLE_CRASH_TEST=true
```

| Aksi | Yang diharapkan |
| --- | --- |
| Kirim penilaian beta | Event `beta_feedback_sent` muncul di Analytics DebugView |
| Kirim error non-fatal uji | Issue baru di Crashlytics, bukan crash |
| Picu crash fatal uji | Aplikasi berhenti; laporan muncul setelah aplikasi dibuka lagi |

Build yang dibagikan ke penguji **tanpa** flag tersebut tidak memiliki tombol
uji crash.

## Analisis log dengan AI

Sebelum log dikirim ke alat AI mana pun:

1. Hapus token, email, ID pengguna, URL privat, dan isi payload.
2. Ganti nilai unik dengan penanda (`<token>`, `<email>`, `<id>`).
3. Minta hipotesis **beserta bukti**, lalu verifikasi dengan kode, test, dan
   reproduksi di perangkat.

Catatan penggunaan AI ada di [`ai-usage.md`](ai-usage.md).
