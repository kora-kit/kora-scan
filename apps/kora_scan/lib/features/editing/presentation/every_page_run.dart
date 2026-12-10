import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class EveryPageRun extends StatelessWidget {
  const new({
    required this.label,
    required this.total,
    required this.done,
    required this.running,
    required this.onStart,
    required this.onStop,
    super.key,
  });

  final String label;
  final int total;
  final int done;
  final bool running;
  final VoidCallback? onStart;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!running) {
      return KoraButton(
        label: label,
        icon: Icons.done_all_rounded,
        variant: KoraButtonVariant.tonal,
        expand: true,
        onPressed: onStart,
      );
    }
    return KoraProgress(
      label: label,
      value: total == 0 ? null : done / total,
      detail: l10n.editingEveryProgress(done, total),
      cancelLabel: l10n.editingStop,
      onCancel: onStop,
    );
  }
}
