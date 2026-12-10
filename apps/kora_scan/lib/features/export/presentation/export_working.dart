import 'package:kora_scan/features/export/domain/export_job.dart';
import 'package:kora_scan/features/export/presentation/export_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ExportWorking extends StatelessWidget {
  const new({required this.export, required this.onCancel, super.key});

  final ExportState export;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final known = export.total > 0;
    final step = switch (export.step) {
      ExportJobStep.pages => l10n.exportStepPages(export.done, export.total),
      ExportJobStep.reading => l10n.exportStepReading(
        export.done,
        export.total,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: KoraProgress(
        label: known ? step : l10n.exportPreparing,
        value: known ? export.done / export.total : null,
        detail: export.documents > 1
            ? l10n.exportStepDocument(export.document, export.documents)
            : null,
        cancelLabel: export.phase == ExportPhase.running
            ? l10n.exportCancelExport
            : null,
        onCancel: onCancel,
        cancelling: export.cancelling,
      ),
    );
  }
}
