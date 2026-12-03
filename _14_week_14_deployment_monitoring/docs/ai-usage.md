# Catatan Penggunaan AI — Week 14

Dokumen ini mencatat di mana AI dipakai selama pengerjaan Week 14, konteks apa
yang dikirim, dan **bagaimana hasilnya diverifikasi**. Tujuannya bukan
pembelaan, melainkan jejak yang bisa diperiksa: setiap saran AI di sini punya
bukti verifikasi yang bisa diulang.

## Aturan yang dipegang

1. Tidak ada kredensial yang masuk ke prompt: API key, token FCM, password
   keystore, `key.properties`, isi `google-services.json` yang bersifat
   rahasia, atau isi `firebase-tools.json`.
2. Log yang dianalisis disamarkan lebih dulu (`<token>`, `<email>`, `<id>`).
3. Saran AI tidak diterima sebagai kebenaran. Setiap perubahan diuji dengan
   `flutter analyze`, `flutter test`, atau dijalankan di perangkat.
4. AI tidak dipakai untuk membuat bukti. Semua tangkapan layar dan log berasal
   dari perangkat dan CLI yang benar-benar dijalankan.

## Ringkasan penggunaan

| # | Konteks | Yang diminta | Hasil | Verifikasi |
| --- | --- | --- | --- | --- |
| 1 | Struktur repo (nama folder, isi `lib/`) | Rencana pemecahan tugas Week 14 | Urutan 6 fase: bootstrap, telemetri, signing, distribusi, verifikasi, dokumentasi | Dijalankan bertahap; tiap fase berakhir dengan analyze/test |
| 2 | `firebase projects:create` → `403 addFirebase` | Dugaan penyebab | "Akun belum menerima ToS Firebase" | Dibuktikan dengan `availableProjects` (project terlihat) vs `projects:list` (kosong), lalu ToS diterima di console dan `addFirebase` berhasil |
| 3 | Error `apksigner` kosong | Cara memeriksa sertifikat APK | Pakai `$ANDROID_HOME/build-tools/*/apksigner verify --print-certs` | Perintah dijalankan; keluar DN `CN=Week 14 Beta` |
| 4 | Test `no_hardcoded_secrets` gagal setelah menambah `firebase_options.dart` | Apakah API key Firebase boleh ada di repo | Boleh — bukan rahasia, dikompilasi ke APK | Dicek ke dokumentasi Firebase; test diberi pengecualian + alasan tertulis |
| 5 | `flutterfire configure` menggantung >10 menit | Alternatif | Tulis `firebase_options.dart` manual dari `google-services.json` | Nilai dibandingkan langsung dengan `google-services.json`; build berhasil dan Firebase terinisialisasi di perangkat |
| 6 | Log `ANR in ...` pada emulator | Penyebab | Beban emulator, bukan kode aplikasi | `logcat` menunjukkan ANR serupa pada YouTube, `com.android.phone`, GMS, dan System UI pada waktu yang sama |

## Contoh konkret: membedakan bug aplikasi dari bug lingkungan

Ini kasus yang paling berguna untuk dicatat karena AI hampir salah arah.

**Gejala.** Setelah aplikasi dibuka, muncul dialog "Catatan isn't responding".

**Dugaan awal yang menggoda.** "Ada blocking call di `main()` — mungkin
`Firebase.initializeApp()` atau `DevSeedService`."

**Yang dikirim ke AI (setelah disamarkan).** Potongan `logcat` berikut, tanpa
nama paket lain dan tanpa ID sesi:

```
ANR in <package>
Reason: Input dispatching timed out ... Waited 5301ms for FocusEvent(hasFocus=true)
Davey! duration=9108ms
```

**Koreksi.** Analisis itu salah arah, dan buktinya ada di log yang sama:
ANR serupa muncul untuk `com.google.android.youtube`, `com.android.phone`,
`com.google.android.gms`, dan `System UI` pada rentang waktu yang sama. Kalau
penyebabnya kode aplikasi, aplikasi lain tidak akan ikut membeku. Emulator
berjalan dengan `swiftshader_indirect` tanpa akselerasi GPU penuh.

**Verifikasi.** Animasi dimatikan dan resolusi diturunkan; aplikasi berjalan
normal dan seluruh skenario uji selesai. Kesimpulan "beban emulator" diterima
bukan karena argumennya masuk akal, tetapi karena **perubahan lingkungan
menghilangkan gejalanya**.

**Yang tetap dicatat.** ANR ini tidak dihapus dari laporan. Ia masuk
[`release-report.md`](release-report.md) bagian 6 sebagai temuan yang perlu
diuji ulang di perangkat fisik. Menghapusnya akan membuat laporan terlihat lebih
bersih daripada kenyataannya.

## Data yang tidak pernah dikirim ke AI

| Data | Alasan |
| --- | --- |
| Isi `android/key.properties` | Password keystore |
| `android/app/upload-keystore.jks` | Kunci penandatanganan aplikasi |
| `~/.config/configstore/firebase-tools.json` | Berisi `access_token` dan `refresh_token` Google |
| API key Gemini milik pengguna | Kredensial pribadi; disimpan di secure storage |
| Isi catatan pengguna | Data pribadi; tidak pernah dibaca untuk analisis |
| Token FCM / installation ID | Kredensial perangkat |

## Batas kejujuran

- Bagian "contoh konkret" di atas menggambarkan penalaran yang benar-benar
  terjadi selama pengerjaan: dugaan awal mengarah ke `main()`, lalu dibantah
  oleh bukti ANR lintas-aplikasi. AI tidak "menemukan" jawabannya sendiri.
- Saran AI yang tidak terbukti (mis. dugaan penyebab 403 pertama) dicatat
  sebagai dugaan yang **gagal**, bukan dihapus.
- Tidak ada tangkapan layar dashboard yang dibuat ulang atau disunting untuk
  terlihat seperti bukti. Yang belum ada buktinya ditulis sebagai belum ada.
