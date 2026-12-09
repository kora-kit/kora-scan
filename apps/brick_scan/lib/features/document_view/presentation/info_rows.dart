import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/document_facts.dart';
import 'package:brick_scan/features/document_view/presentation/document_facts_controller.dart';
import 'package:brick_scan/features/document_view/presentation/document_view_text.dart';
import 'package:brick_scan/features/document_view/presentation/recognition_sheet.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class InfoRows extends ConsumerWidget {
  const new({
    required this.document,
    required this.detail,
    required this.facts,
    super.key,
  });

  final ScanDocument document;
  final DocumentDetail? detail;
  final DocumentFacts? facts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final facts = this.facts;
    final folder = ref.watch(folderNameProvider(document.folderId)).value;
    final text = switch (ref.watch(textStatusProvider(document.id))) {
      AsyncData(value: Ok(:final value)) => l10n.textPagesRead(
        value.summary.done,
        value.summary.total,
      ),
      AsyncData() || AsyncError() => l10n.documentInfoNone,
      AsyncLoading() => null,
    };
    return BrickListSection(
      children: [
        _Row(
          label: l10n.documentInfoTitleRow,
          value: document.title,
          onTap: () => DocumentTitleSheet.show(context, document),
        ),
        _Row(
          label: l10n.documentInfoFolder,
          value: folder ?? l10n.documentNoFolder,
          onTap: () => showMoveDocuments(context, [document]),
        ),
        _Row(
          label: l10n.documentInfoKind,
          value: switch (facts?.importedPdf) {
            null => null,
            true => l10n.documentInfoImported,
            false => l10n.documentInfoScanned,
          },
        ),
        _Row(
          label: l10n.documentInfoCreated,
          value: facts == null ? null : l10n.when(facts.createdAt),
        ),
        _Row(
          label: l10n.documentInfoChanged,
          value: facts == null ? null : l10n.when(facts.changedAt),
        ),
        _Row(label: l10n.documentInfoPageSizes, value: _sizes(l10n)),
        _Row(label: l10n.documentInfoLooks, value: _looks(l10n)),
        _Row(
          label: l10n.documentInfoText,
          value: text,
          onTap: () => RecognitionSheet.show(context, document),
        ),
        _Row(
          label: l10n.documentInfoLanguages,
          value: facts == null
              ? null
              : facts.languages.isEmpty
              ? l10n.documentInfoNone
              : facts.languages.map(l10n.languageName).join(', '),
        ),
        _Row(
          label: l10n.documentInfoRecogniser,
          value: facts == null
              ? null
              : facts.recogniserVersion ?? l10n.documentInfoNone,
        ),
        _Row(
          label: l10n.documentInfoMarkings,
          value: facts == null ? null : '${facts.markings}',
        ),
      ],
    );
  }

  String? _sizes(AppLocalizations l10n) {
    final pages = detail?.pages;
    if (pages == null) return null;
    final sizes = {for (final page in pages) page.pageSize};
    return sizes.length == 1
        ? l10n.pageSize(sizes.first)
        : l10n.documentInfoMixed;
  }

  String? _looks(AppLocalizations l10n) {
    final pages = detail?.pages;
    if (pages == null) return null;
    return {for (final page in pages) l10n.pageLook(page.look)}.join(', ');
  }
}

class _Row extends StatelessWidget {
  const new({required this.label, required this.value, this.onTap});

  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return BrickListItem(
      title: label,
      subtitle: value,
      below: value == null
          ? BrickSkeleton.line(width: context.brick.spacing.xxxl * 2)
          : null,
      onTap: onTap,
    );
  }
}
