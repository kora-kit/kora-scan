import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/editing/presentation/discard_sheet.dart';
import 'package:brick_scan/features/editing/presentation/history_buttons.dart';
import 'package:brick_scan/features/editing/presentation/review_studio_body.dart';
import 'package:brick_scan/features/editing/presentation/save_scan.dart';
import 'package:brick_scan/features/editing/presentation/save_scan_panel.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ReviewStudioScreen extends ConsumerStatefulWidget {
  const new({
    required this.documentId,
    this.pageId,
    this.fresh = false,
    super.key,
  });

  final String documentId;
  final String? pageId;
  final bool fresh;

  @override
  ConsumerState<ReviewStudioScreen> createState() => _ReviewStudioState();
}

class _ReviewStudioState extends ConsumerState<ReviewStudioScreen> {
  Future<void> _save() async {
    if (!widget.fresh) {
      context.pop();
      return;
    }
    if (!await saveScans(context, ref, widget.documentId) || !mounted) return;
    context.pushReplacement(AppRoutes.documentPath(widget.documentId));
  }

  Future<void> _close(int pageCount) async {
    if (!widget.fresh) {
      context.pop();
      return;
    }
    final choice = await DiscardSheet.showSession(
      context,
      pageCount: pageCount,
    );
    if (!mounted) return;
    switch (choice) {
      case DiscardChoice.keepEditing:
        return;
      case DiscardChoice.save:
        await _save();
      case DiscardChoice.discard:
        final provider = saveScanProvider(widget.documentId);
        await ref.read(provider.notifier).discard();
        if (mounted) context.go(AppRoutes.vault);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(documentControllerProvider(widget.documentId));
    final loaded = switch (detail) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final count = loaded?.pages.length ?? 0;
    final save = ref.watch(saveScanProvider(widget.documentId));
    return PopScope(
      canPop: !widget.fresh,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_close(count));
      },
      child: BrickScaffold(
        immersive: true,
        padded: false,
        title: loaded?.document.title ?? l10n.documentTitleFallback,
        actions: [
          HistoryButtons(documentId: widget.documentId),
          if (widget.fresh) ...[
            BrickIconButton(
              icon: Icons.edit_outlined,
              label: l10n.documentToolRename,
              onPressed: loaded == null
                  ? null
                  : () => DocumentTitleSheet.show(context, loaded.document),
            ),
            BrickIconButton(
              icon: Icons.close_rounded,
              label: l10n.editingClose,
              onPressed: save.busy ? null : () => _close(count),
            ),
          ] else
            BrickButton(
              label: l10n.editingDone,
              size: BrickButtonSize.small,
              onPressed: loaded == null ? null : _save,
            ),
        ],
        body: BrickAsyncView<DocumentDetail>(
          state: switch (detail) {
            AsyncData(value: Ok(:final value)) => BrickLoaded(value),
            AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
            AsyncError() => const BrickLoadFailed(DocumentUnexpected('app')),
            AsyncLoading() => const BrickLoading(),
          },
          isEmpty: (value) => value.pages.isEmpty,
          data: (_, value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.fresh) SaveScanPanel(detail: value),
              Expanded(
                child: ReviewStudioBody(
                  detail: value,
                  initialPageId: widget.pageId,
                  fresh: widget.fresh,
                  trailing: widget.fresh
                      ? BrickButton(
                          label: l10n.editingSave,
                          size: BrickButtonSize.small,
                          loading: save.busy,
                          onPressed: _save,
                        )
                      : null,
                ),
              ),
            ],
          ),
          empty: (_) => BrickEmptyState(
            icon: Icons.description_outlined,
            title: l10n.documentsEmptyTitle,
          ),
          error: (_, failure) => BrickEmptyState(
            icon: Icons.error_outline,
            title: l10n.documentFailure(
              failure is DocumentFailure
                  ? failure
                  : const DocumentUnexpected('app'),
            ),
            action: BrickButton(
              label: l10n.vaultRetry,
              variant: BrickButtonVariant.secondary,
              onPressed: () =>
                  ref.invalidate(documentControllerProvider(widget.documentId)),
            ),
          ),
        ),
      ),
    );
  }
}
