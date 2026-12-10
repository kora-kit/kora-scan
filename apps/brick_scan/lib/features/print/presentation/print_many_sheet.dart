import 'dart:async';

import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';
import 'package:brick_scan/features/print/presentation/print_failure_text.dart';
import 'package:brick_scan/features/print/presentation/print_many_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PrintManySheet extends ConsumerStatefulWidget {
  const new({required this.documents, super.key});

  final List<ScanDocument> documents;

  static Future<void> show(
    BuildContext context,
    List<ScanDocument> documents,
  ) => BrickBottomSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context).printManyTitle(documents.length),
    builder: (_) => PrintManySheet(documents: documents),
  );

  @override
  ConsumerState<PrintManySheet> createState() => _PrintManySheetState();
}

class _PrintManySheetState extends ConsumerState<PrintManySheet> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final paper = ExportPaper.defaultFor(
      Localizations.localeOf(context).countryCode,
    );
    final controller = ref.read(printManyControllerProvider.notifier);
    final documents = [
      for (final document in widget.documents)
        (id: document.id, title: document.title),
    ];
    unawaited(
      Future.microtask(
        () => controller.start(paper: paper, documents: documents),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(printManyControllerProvider, (_, next) {
      if (next.phase != PrintManyPhase.finished) return;
      if (next.sent > 0) {
        BrickToast.show(
          context,
          message: l10n.printManySent(next.sent, next.count),
          icon: Icons.print_outlined,
          tone: BrickTone.success,
          live: true,
        );
      }
      Navigator.of(context).pop();
    });
    final printing = ref.watch(printManyControllerProvider);
    final failure = printing.failure;
    if (failure != null) {
      return _Stopped(
        documents: widget.documents,
        printing: printing,
        failure: failure,
      );
    }
    final pages = printing.total == 0 ? 0.0 : printing.done / printing.total;
    return BrickProgress(
      label: l10n.printManyStep(printing.index + 1, widget.documents.length),
      detail: printing.total == 0
          ? l10n.printPreparing
          : l10n.exportStepPages(printing.done, printing.total),
      value: (printing.index + pages) / widget.documents.length,
      cancelLabel: l10n.exportCancelPrinting,
      onCancel: ref.read(printManyControllerProvider.notifier).cancel,
      cancelling: printing.cancelling,
    );
  }
}

class _Stopped extends StatelessWidget {
  const new({
    required this.documents,
    required this.printing,
    required this.failure,
  });

  final List<ScanDocument> documents;
  final PrintManyState printing;
  final PrintFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: l10n.printFailure(failure),
          tone: BrickTone.danger,
          icon: Icons.error_outline,
        ),
        SizedBox(height: tokens.spacing.sm),
        Text(
          l10n.printManyStopped(
            printing.failedTitle ?? '',
            printing.sent,
            printing.count,
          ),
          style: tokens.typography.callout.copyWith(color: tokens.colors.muted),
        ),
        SizedBox(height: tokens.spacing.md),
        if (failure is PrintUnavailable) ...[
          BrickButton(
            label: l10n.exportSaveAsPdf,
            icon: Icons.picture_as_pdf_outlined,
            expand: true,
            onPressed: () {
              final opener = Navigator.of(context)..pop();
              unawaited(
                ExportSheet.showMany(
                  opener.context,
                  documents,
                  format: ExportFormat.pdf,
                ),
              );
            },
          ),
          SizedBox(height: tokens.spacing.sm),
        ],
        BrickButton(
          label: l10n.printClose,
          variant: BrickButtonVariant.secondary,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
