import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Uji Crashlytics hanya aktif bila diminta eksplisit saat build:
///
/// ```bash
/// flutter build apk --release --dart-define=ENABLE_CRASH_TEST=true
/// ```
///
/// Tanpa flag ini tombol uji tidak dirender, sehingga build yang dibagikan
/// ke penguji tidak punya jalan untuk sengaja membuat aplikasi berhenti.
const crashTestEnabled = bool.fromEnvironment('ENABLE_CRASH_TEST');

/// Aksi uji untuk memverifikasi Crashlytics menerima laporan.
///
/// Dipakai hanya pada build/perangkat uji. Tidak pernah memuat data pribadi.
class CrashTestService {
  const CrashTestService();

  /// Mengirim satu error non-fatal beserta stack trace.
  Future<void> sendNonFatal() async {
    await FirebaseCrashlytics.instance.recordError(
      Exception('Uji non-fatal Week 14'),
      StackTrace.current,
      reason: 'Verifikasi dashboard Crashlytics',
    );
  }

  /// Memicu crash fatal. Aplikasi akan berhenti; buka ulang untuk melihat
  /// laporan terkirim pada kesempatan berikutnya.
  void triggerFatal() {
    if (kDebugMode) {
      debugPrint('Fatal crash uji dipicu (ENABLE_CRASH_TEST).');
    }
    FirebaseCrashlytics.instance.crash();
  }
}
