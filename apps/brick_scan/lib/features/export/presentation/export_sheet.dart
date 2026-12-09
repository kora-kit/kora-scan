import 'dart:async';

import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_job.dart';
import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/domain/size_limit.dart';
import 'package:brick_scan/features/export/presentation/export_bar.dart';
import 'package:brick_scan/features/export/presentation/export_controller.dart';
import 'package:brick_scan/features/export/presentation/export_failure_text.dart';
import 'package:brick_scan/features/export/presentation/export_options_list.dart';
import 'package:brick_scan/features/export/presentation/export_working.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ExportSheet extends ConsumerWidget {
  const new({required this.seed, required this.items, super.key});

  final ExportSeed seed;
  final List<ExportJobItem> items;

  static Future<void> show(
    BuildContext context,
    ScanDocument document, {
    List<String>? pageIds,
    ExportFormat? format,
  }) => showMany(context, [document], pageIds: pageIds, format: format);

  static Future<void> showMany(
    BuildContext context,
    List<ScanDocument> documents, {
    List<String>? pageIds,
    ExportFormat? format,
  }) async {
    if (documents.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final remembered = await ProviderScope.containerOf(
      context,
      listen: false,
    ).read(exportPreferencesProvider).read();
    if (!context.mounted) return;
    final seed = ExportSeed(
      documentIds: [for (final document in documents) document.id],
      format:
          format ??
          (pageIds == null
              ? remembered?.format ?? ExportFormat.pdf
              : ExportFormat.images),
      paper: remembered?.paper,
      pageIds: pageIds,
    );
    await BrickBottomSheet.show<void>(
      context: context,
      title: documents.length == 1
          ? documents.single.title
          : l10n.exportDocumentsTitle(documents.length),
      closeLabel: l10n.exportClose,
      builder: (_) => ExportSheet(
        seed: seed,
        items: [
          for (final document in documents)
            (id: document.id, title: document.title),
        ],
      ),
    );
  }

  Future<void> _offerSmallest(
    BuildContext context,
    ExportState export,
    ExportController controller,
  ) async {
    final l10n = AppLocalizations.of(context);
    final keep = await BrickConfirmSheet.show(
      context: context,
      title: l10n.exportOverTargetTitle,
      message: l10n.exportOverTargetMessage(
        (export.targetBytes ?? 0) / bytesPerMegabyte,
        (export.smallestBytes ?? 0) / bytesPerMegabyte,
      ),
      confirmLabel: l10n.exportOverTargetShare,
      cancelLabel: l10n.exportOverTargetCancel,
      destructive: false,
    );
    await (keep ? controller.useSmallest() : controller.dropSmallest());
  }

  void _finished(BuildContext context, ExportState export) {
    final l10n = AppLocalizations.of(context);
    final message = switch (export.result) {
      ExportResult.saved => l10n.exportSaved(
        (export.savedBytes ?? 0) / bytesPerMegabyte,
      ),
      ExportResult.shared => l10n.exportShared,
      ExportResult.noPrinter => l10n.exportNoPrinter,
      ExportResult.printed || ExportResult.dismissed || null => null,
    };
    if (message != null) {
      BrickToast.show(
        context,
        message: message,
        tone: export.result == ExportResult.noPrinter
            ? BrickTone.warning
            : BrickTone.success,
        live: true,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = exportControllerProvider(seed.documentIds.join(','));
    final controller = ref.read(provider.notifier);
    ref.listen(provider, (previous, next) {
      if (next.phase == previous?.phase) return;
      if (next.phase == ExportPhase.done) _finished(context, next);
      if (next.phase == ExportPhase.overTarget) {
        unawaited(_offerSmallest(context, next, controller));
      }
    });
    final export = ref.watch(provider);
    final failure = export.failure;
    if (export.phase == ExportPhase.running ||
        export.phase == ExportPhase.handing) {
      return ExportWorking(export: export, onCancel: controller.cancel);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          BrickStatusBanner(
            message: l10n.exportFailure(failure),
            tone: BrickTone.danger,
            icon: Icons.error_outline_rounded,
          ),
          SizedBox(height: context.brick.spacing.md),
        ],
        ExportOptionsList(seed: seed, items: items),
        ExportBar(seed: seed, items: items),
      ],
    );
  }
}
