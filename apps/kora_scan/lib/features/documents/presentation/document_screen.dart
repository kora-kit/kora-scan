import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/document_view/domain/document_tool.dart';
import 'package:kora_scan/features/document_view/presentation/document_body.dart';
import 'package:kora_scan/features/document_view/presentation/document_menu.dart';
import 'package:kora_scan/features/document_view/presentation/document_shape.dart';
import 'package:kora_scan/features/document_view/presentation/document_tool_links.dart';
import 'package:kora_scan/features/document_view/presentation/document_top_row.dart';
import 'package:kora_scan/features/document_view/presentation/tool_bar.dart';
import 'package:kora_scan/features/document_view/presentation/undo_bar.dart';
import 'package:kora_scan/features/documents/domain/document_detail.dart';
import 'package:kora_scan/features/documents/domain/document_failure.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/documents/presentation/document_controller.dart';
import 'package:kora_scan/features/documents/presentation/document_failure_text.dart';
import 'package:kora_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class DocumentScreen extends ConsumerWidget {
  const new({required this.documentId, super.key});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(documentControllerProvider(documentId));
    final notice = ref.watch(documentNoticeProvider(documentId));
    final shape = ref.watch(documentShapeProvider(documentId));
    final document = switch (detail) {
      AsyncData(value: Ok(:final value)) => value.document,
      _ => null,
    };
    void run(DocumentTool tool) {
      if (document != null) {
        unawaited(runDocumentTool(context, ref, tool, document));
      }
    }

    Future<void> more() async {
      if (document == null || shape == null) return;
      final tool = await showDocumentMenu(
        context,
        title: document.title,
        shape: shape,
        pinned: document.pinnedAt != null,
      );
      if (tool != null && context.mounted) run(tool);
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            run(DocumentTool.find),
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
            run(DocumentTool.find),
      },
      child: Focus(
        autofocus: true,
        child: KoraScaffold(
          immersive: true,
          padded: false,
          bottomNavigation: shape == null || document == null
              ? null
              : ToolBar(shape: shape, onTool: run),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DocumentTopRow(
                title: document?.title ?? l10n.documentTitleFallback,
                onRename: document == null
                    ? null
                    : () => _rename(context, document),
                onFind: document == null ? null : () => run(DocumentTool.find),
                onShare: document == null
                    ? null
                    : () => run(DocumentTool.share),
                onMore: document == null ? null : more,
              ),
              if (notice != null)
                KoraStatusBanner(
                  message: l10n.documentFailure(notice),
                  tone: KoraTone.danger,
                  icon: Icons.error_outline,
                ),
              UndoBar(documentId: documentId),
              Expanded(
                child: KoraAsyncView<DocumentDetail>(
                  state: _loadState(detail),
                  isEmpty: (value) => value.pages.isEmpty,
                  data: (_, value) => DocumentBody(
                    detail: value,
                    onOpen: (page) => context.push(
                      AppRoutes.pageViewLocation(documentId, pageId: page.id),
                    ),
                    onRename: (title) =>
                        _rename(context, value.document, suggestion: title),
                  ),
                  empty: (_) => KoraEmptyState(
                    icon: Icons.description_outlined,
                    title: l10n.documentsEmptyTitle,
                  ),
                  error: (_, failure) =>
                      _DocumentError(documentId: documentId, failure: failure),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _rename(
  BuildContext context,
  ScanDocument document, {
  String? suggestion,
}) => DocumentTitleSheet.show(context, document, suggestion: suggestion);

class _DocumentError extends ConsumerWidget {
  const new({required this.documentId, required this.failure});

  final String documentId;
  final Object failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    return KoraEmptyState(
      icon: Icons.error_outline,
      title: l10n.documentFailure(
        failure is DocumentFailure ? failure : const DocumentUnexpected('app'),
      ),
      action: KoraButton(
        label: l10n.vaultRetry,
        variant: KoraButtonVariant.secondary,
        onPressed: () =>
            ref.read(documentControllerProvider(documentId).notifier).reload(),
      ),
    );
  }
}

KoraLoadState<DocumentDetail> _loadState(
  AsyncValue<Result<DocumentDetail, DocumentFailure>> detail,
) => switch (detail) {
  AsyncData(value: Ok(:final value)) => KoraLoaded(value),
  AsyncData(value: Err(:final failure)) => KoraLoadFailed(failure),
  AsyncError() => const KoraLoadFailed(DocumentUnexpected('app.unexpected')),
  AsyncLoading() => const KoraLoading(),
};
