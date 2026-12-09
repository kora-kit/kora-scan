import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class CombineWorking extends StatelessWidget {
  const new({
    required this.label,
    required this.done,
    required this.total,
    required this.cancelling,
    required this.onCancel,
    super.key,
  });

  final String label;
  final int done;
  final int total;
  final bool cancelling;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.brick.spacing.page),
        child: BrickProgress(
          label: label,
          value: total == 0 ? null : done / total,
          detail: total == 0 ? null : l10n.exportPagesDone(done, total),
          cancelLabel: l10n.exportCancel,
          onCancel: onCancel,
          cancelling: cancelling,
        ),
      ),
    );
  }
}
