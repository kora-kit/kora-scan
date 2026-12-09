import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_actions.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/page_actions.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/text/presentation/text_status_strip.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentScreen extends ConsumerWidget {
  const new({required this.documentId, super.key});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(documentControllerProvider(documentId));
    final notice = ref.watch(documentNoticeProvider(documentId));
    final loaded = switch (detail) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    return BrickScaffold(
      title: loaded?.document.title ?? l10n.documentTitleFallback,
      actions: [
        if (loaded != null)
          BrickButton(
            label: l10n.documentOptions,
            variant: BrickButtonVariant.quiet,
            onPressed: () => showDocumentActions(context, ref, loaded.document),
          ),
      ],
      banner: notice == null
          ? null
          : BrickStatusBanner(
              message: l10n.documentFailure(notice),
              tone: BrickTone.danger,
              icon: Icons.error_outline,
            ),
      body: BrickAsyncView<DocumentDetail>(
        state: _loadState(detail),
        isEmpty: (value) => value.pages.isEmpty,
        data: (_, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextStatusStrip(documentId: documentId),
            Expanded(child: _PageGrid(detail: value)),
          ],
        ),
        empty: (_) => BrickEmptyState(
          icon: Icons.description_outlined,
          title: l10n.documentsEmptyTitle,
        ),
        error: (_, failure) =>
            _DocumentError(documentId: documentId, failure: failure),
      ),
    );
  }
}

const double _pageAspectRatio = 3 / 4;

class _PageGrid extends ConsumerWidget {
  const new({required this.detail});

  final DocumentDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return BrickTileGrid<ScanPage>(
      items: detail.pages,
      keyOf: (page) => page.id,
      labelOf: (page) => l10n.pageLabel(page.position + 1),
      aspectRatio: _pageAspectRatio,
      onOpen: (page) => showPageActions(
        context,
        ref,
        documentId: detail.document.id,
        page: page,
        pageCount: detail.pages.length,
      ),
      tileBuilder: (_, page) => _PageTile(page: page),
    );
  }
}

class _PageTile extends ConsumerWidget {
  const new({required this.page});

  final ScanPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preview = ref.watch(pagePreviewProvider(page));
    return BrickMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: switch (preview) {
        AsyncData(value: Ok(:final value)) => MemoryImage(value),
        _ => null,
      },
      caption: AppLocalizations.of(context).pageLabel(page.position + 1),
    );
  }
}

class _DocumentError extends ConsumerWidget {
  const new({required this.documentId, required this.failure});

  final String documentId;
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
        onPressed: () =>
            ref.read(documentControllerProvider(documentId).notifier).reload(),
      ),
    );
  }
}

BrickLoadState<DocumentDetail> _loadState(
  AsyncValue<Result<DocumentDetail, DocumentFailure>> detail,
) {
  return switch (detail) {
    AsyncData(value: Ok(:final value)) => BrickLoaded(value),
    AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
    AsyncError() => const BrickLoadFailed(DocumentUnexpected('app.unexpected')),
    AsyncLoading() => const BrickLoading(),
  };
}
