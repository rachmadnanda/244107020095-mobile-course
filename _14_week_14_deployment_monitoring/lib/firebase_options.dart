// File ini dihasilkan dari konfigurasi Firebase project `week14-catatan-beta`.
//
// Isinya BUKAN rahasia: nilai-nilai ini juga dikompilasi ke dalam aplikasi dan
// bisa dibaca siapa pun yang memegang APK. Jangan pernah menambahkan kunci
// rahasia (service account, token, password) ke file ini.
//
// Kalau project Firebase berubah, ambil ulang `google-services.json` lalu
// sesuaikan nilai di bawah.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Opsi default Firebase untuk tiap platform.
///
/// Hanya Android yang dikonfigurasi pada Week 14. Platform lain melempar
/// `UnsupportedError` agar kesalahan konfigurasi terlihat jelas, bukan diam-diam
/// memakai nilai yang salah.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions belum dikonfigurasi untuk web. '
        'Jalankan `flutterfire configure` bila web dibutuhkan.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions belum dikonfigurasi untuk platform ini. '
          'Week 14 hanya menargetkan Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBFgOgWRxDhUG11wO04-5aWddU1h_ET2RM',
    appId: '1:545816378719:android:eafd7f0d45223b7e3b0aea',
    messagingSenderId: '545816378719',
    projectId: 'week14-catatan-beta',
    storageBucket: 'week14-catatan-beta.firebasestorage.app',
  );
}
