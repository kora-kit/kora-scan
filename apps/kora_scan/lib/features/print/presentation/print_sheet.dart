import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/export/domain/export_paper.dart';
import 'package:kora_scan/features/export/domain/export_request.dart';
import 'package:kora_scan/features/export/presentation/export_sheet.dart';
import 'package:kora_scan/features/print/domain/print_failure.dart';
import 'package:kora_scan/features/print/presentation/print_controller.dart';
import 'package:kora_scan/features/print/presentation/print_failure_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class PrintSheet extends ConsumerStatefulWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      KoraBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).printTitle,
        builder: (_) => PrintSheet(document: document),
      );

  @override
  ConsumerState<PrintSheet> createState() => _PrintSheetState();
}

class _PrintSheetState extends ConsumerState<PrintSheet> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final paper = ExportPaper.defaultFor(
      Localizations.localeOf(context).countryCode,
    );
    final controller = ref.read(
      printControllerProvider(widget.document.id).notifier,
    );
    unawaited(
      Future.microtask(
        () => controller.start(paper: paper, name: widget.document.title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = printControllerProvider(widget.document.id);
    ref.listen(provider, (_, next) {
      if (next.phase != PrintPhase.finished) return;
      if (next.sent) {
        KoraToast.show(
          context,
          message: l10n.exportPrintSent,
          icon: Icons.print_outlined,
          tone: KoraTone.success,
          live: true,
        );
      }
      Navigator.of(context).pop();
    });
    final printing = ref.watch(provider);
    final failure = printing.failure;
    if (failure != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KoraStatusBanner(
            message: l10n.printFailure(failure),
            tone: KoraTone.danger,
            icon: Icons.error_outline,
          ),
          SizedBox(height: context.kora.spacing.md),
          if (failure is PrintUnavailable) ...[
            KoraButton(
              label: l10n.exportSaveAsPdf,
              icon: Icons.picture_as_pdf_outlined,
              expand: true,
              onPressed: () {
                final opener = Navigator.of(context)..pop();
                unawaited(
                  ExportSheet.show(
                    opener.context,
                    widget.document,
                    format: ExportFormat.pdf,
                  ),
                );
              },
            ),
            SizedBox(height: context.kora.spacing.sm),
          ],
          KoraButton(
            label: l10n.printClose,
            variant: KoraButtonVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    }
    return KoraProgress(
      label: printing.total == 0
          ? l10n.printPreparing
          : l10n.exportStepPages(printing.done, printing.total),
      value: printing.total == 0 ? null : printing.done / printing.total,
      cancelLabel: l10n.exportCancelPrinting,
      onCancel: ref.read(provider.notifier).cancel,
      cancelling: printing.cancelling,
    );
  }
}
