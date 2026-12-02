/// Kontrak telemetri aplikasi.
///
/// Antarmuka ini sengaja sempit: hanya aksi yang sudah ditinjau boleh dicatat.
/// Dengan begitu tidak ada jalan pintas untuk mengirim isi catatan, API key,
/// email, atau pengenal pengguna ke layanan monitoring.
abstract interface class Telemetry {
  /// Mencatat bahwa penguji beta mengirim penilaian.
  ///
  /// Yang dikirim hanya nama layar dan skor 1–5. Teks bebas tidak pernah
  /// dikirim karena bisa memuat data pribadi tanpa disadari.
  Future<void> logBetaFeedback({
    required int rating,
    required String screenName,
  });
}

/// Implementasi aman untuk test dan lingkungan tanpa Firebase.
///
/// Semua panggilan diabaikan, sehingga widget test tidak memerlukan
/// `Firebase.initializeApp()` maupun jaringan.
class NoopTelemetry implements Telemetry {
  const NoopTelemetry();

  @override
  Future<void> logBetaFeedback({
    required int rating,
    required String screenName,
  }) async {}
}
