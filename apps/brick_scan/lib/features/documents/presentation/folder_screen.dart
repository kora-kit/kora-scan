import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/documents/presentation/import_choice.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_controller.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_summary_sheet.dart';
import 'package:brick_scan/features/text/presentation/document_text_chip.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FolderScreen extends ConsumerStatefulWidget {
  const new({required this.folderId, required this.title, super.key});

  final String? folderId;
  final String title;

  @override
  ConsumerState<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends ConsumerState<FolderScreen> {
  DocumentFailure? _failure;
  bool _importing = false;

  Future<void> _import() async {
    final choice = await showImportChoices(context);
    if (!mounted) return;
    switch (choice) {
      case null:
        return;
      case ImportChoice.images:
        await _importImages();
      case ImportChoice.pdfs:
        await _importFiles(text: false);
      case ImportChoice.textFiles:
        await _importFiles(text: true);
      case ImportChoice.find:
        await context.push(AppRoutes.finderLocation(widget.folderId));
    }
  }

  Future<void> _importFiles({required bool text}) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(
      pdfImportControllerProvider(widget.folderId).notifier,
    );
    setState(() => _importing = true);
    final summary = await (text
        ? controller.importTextFiles(l10n.textImportUntitled)
        : controller.importPdfs(l10n.pdfImportUntitled));
    if (!mounted) return;
    setState(() => _importing = false);
    if (summary != null) await PdfImportSummarySheet.show(context, summary);
  }

  Future<void> _importImages() async {
    final title = AppLocalizations.of(context).defaultTitle;
    setState(() => _importing = true);
    final failure = await ref
        .read(folderDocumentsControllerProvider(widget.folderId).notifier)
        .importImages(title);
    if (!mounted) return;
    setState(() {
      _failure = failure;
      _importing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final documents = ref.watch(
      folderDocumentsControllerProvider(widget.folderId),
    );
    final failure = _failure;
    return BrickScaffold(
      title: widget.title,
      largeTitle: true,
      actions: [
        BrickButton(
          label: l10n.searchOpen,
          icon: Icons.search,
          variant: BrickButtonVariant.quiet,
          onPressed: () =>
              context.push(AppRoutes.searchLocation(widget.folderId)),
        ),
      ],
      banner: failure == null
          ? null
          : BrickStatusBanner(
              message: l10n.documentFailure(failure),
              tone: BrickTone.danger,
              icon: Icons.error_outline,
            ),
      primaryAction: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrickButton(
            label: l10n.captureScan,
            icon: Icons.document_scanner_outlined,
            expand: true,
            onPressed: () =>
                context.push(AppRoutes.captureLocation(widget.folderId)),
          ),
          SizedBox(height: context.brick.spacing.sm),
          BrickButton(
            label: l10n.documentsImport,
            variant: BrickButtonVariant.secondary,
            icon: Icons.file_open_outlined,
            loading: _importing,
            expand: true,
            onPressed: _import,
          ),
        ],
      ),
      body: BrickAsyncView<List<ScanDocument>>(
        state: _loadState(documents),
        isEmpty: (value) => value.isEmpty,
        data: (_, value) => _DocumentList(documents: value),
        empty: (_) => BrickEmptyState(
          icon: Icons.description_outlined,
          title: l10n.documentsEmptyTitle,
          message: l10n.documentsEmptyMessage,
        ),
        error: (_, failure) =>
            _FolderError(folderId: widget.folderId, failure: failure),
      ),
    );
  }
}

class _DocumentList extends StatelessWidget {
  const new({required this.documents});

  final List<ScanDocument> documents;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return ListView(
      padding: EdgeInsets.all(tokens.spacing.md),
      children: [
        BrickSectionHeader(
          title: l10n.documentsSection,
          detail: '${documents.length}',
        ),
        BrickCard(
          padding: EdgeInsets.all(tokens.spacing.xs),
          child: Column(
            children: [
              for (final document in documents)
                BrickListItem(
                  key: ValueKey(document.id),
                  icon: Icons.description_rounded,
                  hue: BrickHue.accent,
                  title: document.title,
                  below: Wrap(
                    spacing: tokens.spacing.sm,
                    runSpacing: tokens.spacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.documentsPageCount(document.pageCount),
                        style: tokens.typography.mono.copyWith(
                          color: tokens.colors.muted,
                        ),
                      ),
                      DocumentTextChip(documentId: document.id),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push(AppRoutes.documentPath(document.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FolderError extends ConsumerWidget {
  const new({required this.folderId, required this.failure});

  final String? folderId;
  final Object failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    return BrickEmptyState(
      icon: Icons.error_outline,
      title: l10n.documentFailure(
        failure is DocumentFailure ? failure : const DocumentUnexpected('app'),
      ),
      action: BrickButton(
        label: l10n.vaultRetry,
        variant: BrickButtonVariant.secondary,
        onPressed: () => ref
            .read(folderDocumentsControllerProvider(folderId).notifier)
            .reload(),
      ),
    );
  }
}

BrickLoadState<List<ScanDocument>> _loadState(
  AsyncValue<Result<List<ScanDocument>, DocumentFailure>> documents,
) {
  return switch (documents) {
    AsyncData(value: Ok(:final value)) => BrickLoaded(value),
    AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
    AsyncError() => const BrickLoadFailed(DocumentUnexpected('app.unexpected')),
    AsyncLoading() => const BrickLoading(),
  };
}
