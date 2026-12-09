import 'package:brick_scan/features/combine/presentation/combine_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class CombineWorking extends StatelessWidget {
  const new({required this.combine, required this.onCancel, super.key});

  final CombineState combine;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickProgress(
      label: l10n.combineWorking,
      value: combine.total == 0 ? null : combine.done / combine.total,
      detail: combine.total == 0
          ? null
          : l10n.exportPagesDone(combine.done, combine.total),
      cancelLabel: l10n.exportCancel,
      onCancel: onCancel,
      cancelling: combine.cancelling,
    );
  }
}
