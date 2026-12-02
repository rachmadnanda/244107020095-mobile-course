import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week_14_deployment_monitoring/core/telemetry/telemetry.dart';
import 'package:week_14_deployment_monitoring/core/telemetry/telemetry_providers.dart';
import 'package:week_14_deployment_monitoring/features/settings/presentation/widgets/beta_feedback_dialog.dart';

/// Fake yang merekam panggilan agar test bisa memeriksa isi event.
class RecordingTelemetry implements Telemetry {
  final calls = <({int rating, String screenName})>[];

  @override
  Future<void> logBetaFeedback({
    required int rating,
    required String screenName,
  }) async {
    calls.add((rating: rating, screenName: screenName));
  }
}

/// Fake yang selalu gagal, untuk memastikan UI tidak menutup dialog diam-diam.
class FailingTelemetry implements Telemetry {
  @override
  Future<void> logBetaFeedback({
    required int rating,
    required String screenName,
  }) async {
    throw StateError('jaringan mati');
  }
}

Widget _app(Telemetry telemetry) {
  return ProviderScope(
    overrides: [telemetryProvider.overrideWithValue(telemetry)],
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showBetaFeedbackDialog(context),
            child: const Text('buka'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('mengirim skor dan nama layar saja', (tester) async {
    final telemetry = RecordingTelemetry();
    await tester.pumpWidget(_app(telemetry));

    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('beta-rating-2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('beta-feedback-send')));
    await tester.pumpAndSettle();

    expect(telemetry.calls, hasLength(1));
    expect(telemetry.calls.single.rating, 2);
    expect(telemetry.calls.single.screenName, BetaFeedbackDialog.screenName);
    expect(find.text('Terima kasih, penilaian 2/5 terkirim'), findsOneWidget);
    // Dialog tertutup setelah berhasil.
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('tidak ada kolom teks bebas di dialog', (tester) async {
    final telemetry = RecordingTelemetry();
    await tester.pumpWidget(_app(telemetry));

    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    // Jaminan privasi: satu-satunya input adalah chip skor.
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(ChoiceChip), findsNWidgets(5));
  });

  testWidgets('gagal kirim menampilkan pesan dan dialog tetap terbuka', (
    tester,
  ) async {
    await tester.pumpWidget(_app(FailingTelemetry()));

    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('beta-feedback-send')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal mengirim umpan balik'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
