import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_telemetry.dart';
import 'telemetry.dart';

/// Titik wiring telemetri.
///
/// Test menimpa provider ini dengan fake agar tidak menyentuh Firebase.
final telemetryProvider = Provider<Telemetry>((ref) {
  return const FirebaseTelemetry();
});
