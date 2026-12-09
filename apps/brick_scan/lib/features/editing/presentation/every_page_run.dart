import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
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
      return BrickButton(
        label: label,
        icon: Icons.done_all_rounded,
        variant: BrickButtonVariant.tonal,
        expand: true,
        onPressed: onStart,
      );
    }
    return BrickProgress(
      label: label,
      value: total == 0 ? null : done / total,
      detail: l10n.editingEveryProgress(done, total),
      cancelLabel: l10n.editingStop,
      onCancel: onStop,
    );
  }
}
