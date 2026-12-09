import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/document_facts.dart';
import 'package:brick_scan/features/document_view/presentation/document_facts_controller.dart';
import 'package:brick_scan/features/document_view/presentation/document_view_text.dart';
import 'package:brick_scan/features/document_view/presentation/info_rows.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentInfoSheet extends ConsumerWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).documentInfoTitle,
        closeLabel: AppLocalizations.of(context).documentInfoClose,
        grouped: true,
        builder: (_) => DocumentInfoSheet(document: document),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final facts = ref.watch(documentFactsProvider(document.id));
    final detail = switch (ref.watch(documentControllerProvider(document.id))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    if (facts case AsyncData(value: Err(:final failure))) {
      return BrickStatusBanner(
        message: l10n.documentFailure(failure),
        tone: BrickTone.warning,
        icon: Icons.warning_amber_rounded,
      );
    }
    final known = switch (facts) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoStats(document: detail?.document ?? document, facts: known),
        SizedBox(height: context.brick.spacing.md),
        InfoRows(
          document: detail?.document ?? document,
          detail: detail,
          facts: known,
        ),
      ],
    );
  }
}

class _InfoStats extends StatelessWidget {
  const new({required this.document, required this.facts});

  final ScanDocument document;
  final DocumentFacts? facts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final facts = this.facts;
    return BrickStatGroup(
      stats: [
        BrickStat(
          label: l10n.documentInfoPages,
          value: '${document.pageCount}',
        ),
        BrickStat(
          label: l10n.documentInfoSize,
          value: facts == null ? '' : l10n.storedSize(facts.storedBytes),
          caption: l10n.documentInfoSizeNote,
        ),
      ],
    );
  }
}
