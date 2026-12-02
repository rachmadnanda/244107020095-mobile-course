import 'package:firebase_analytics/firebase_analytics.dart';

import 'telemetry.dart';

/// Telemetri produksi berbasis Firebase Analytics.
///
/// Nama event dan parameter dibatasi pada nilai yang sudah disepakati
/// (lihat `docs/telemetry.md`). Jangan menambahkan parameter bebas di sini.
class FirebaseTelemetry implements Telemetry {
  const FirebaseTelemetry();

  static const betaFeedbackEvent = 'beta_feedback_sent';

  @override
  Future<void> logBetaFeedback({
    required int rating,
    required String screenName,
  }) {
    return FirebaseAnalytics.instance.logEvent(
      name: betaFeedbackEvent,
      parameters: <String, Object>{
        'screen_name': screenName,
        // Skor dibatasi 1–5 agar nilainya kategorikal, bukan teks bebas.
        'rating': rating.clamp(1, 5),
      },
    );
  }
}
