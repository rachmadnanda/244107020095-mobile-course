import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/telemetry/telemetry_providers.dart';

/// Membuka dialog umpan balik beta.
Future<void> showBetaFeedbackDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const BetaFeedbackDialog(),
  );
}

/// Dialog umpan balik beta.
///
/// Hanya skor 1–5 yang dikirim sebagai event Analytics. Tidak ada kolom teks
/// bebas, jadi tidak mungkin ada data pribadi yang ikut tanpa disadari.
class BetaFeedbackDialog extends ConsumerStatefulWidget {
  const BetaFeedbackDialog({super.key});

  static const screenName = 'settings';

  @override
  ConsumerState<BetaFeedbackDialog> createState() => _BetaFeedbackDialogState();
}

class _BetaFeedbackDialogState extends ConsumerState<BetaFeedbackDialog> {
  int _rating = 4;
  bool _sending = false;

  Future<void> _send() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _sending = true);
    try {
      await ref
          .read(telemetryProvider)
          .logBetaFeedback(
            rating: _rating,
            screenName: BetaFeedbackDialog.screenName,
          );
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Terima kasih, penilaian $_rating/5 terkirim')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengirim umpan balik: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Umpan balik beta'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Seberapa puas Anda dengan versi beta ini?'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            children: [
              for (var score = 1; score <= 5; score++)
                ChoiceChip(
                  key: Key('beta-rating-$score'),
                  label: Text('$score'),
                  selected: _rating == score,
                  onSelected: _sending
                      ? null
                      : (_) => setState(() => _rating = score),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Yang dikirim hanya skor dan nama layar. Tidak ada teks, '
            'email, atau isi catatan yang diunggah.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('beta-feedback-send'),
          onPressed: _sending ? null : _send,
          child: _sending
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Kirim'),
        ),
      ],
    );
  }
}
