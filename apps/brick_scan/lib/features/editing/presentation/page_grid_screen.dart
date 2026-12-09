import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/editing/presentation/edit_undo_bar.dart';
import 'package:brick_scan/features/editing/presentation/history_buttons.dart';
import 'package:brick_scan/features/editing/presentation/page_grid_actions.dart';
import 'package:brick_scan/features/editing/presentation/page_grid_parts.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PageGridScreen extends ConsumerStatefulWidget {
  const new({required this.documentId, super.key});

  final String documentId;

  @override
  ConsumerState<PageGridScreen> createState() => _PageGridScreenState();
}

class _PageGridScreenState extends ConsumerState<PageGridScreen> {
  bool _selecting = false;
  Set<String> _chosen = {};

  void _toggle(String id) => setState(() {
    _selecting = true;
    _chosen = _chosen.contains(id)
        ? ({..._chosen}..remove(id))
        : {..._chosen, id};
  });

  void _leave() => setState(() {
    _selecting = false;
    _chosen = {};
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(documentControllerProvider(widget.documentId));
    final loaded = switch (detail) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final pages = loaded?.pages ?? const [];
    final chosen = _chosen.where((id) => pages.any((p) => p.id == id)).toSet();
    final all = pages.isNotEmpty && chosen.length == pages.length;
    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _leave();
      },
      child: BrickScaffold(
        title: _selecting
            ? l10n.editingSelectedCount(chosen.length)
            : l10n.editingGridTitle(pages.length),
        padded: false,
        actions: [
          HistoryButtons(documentId: widget.documentId),
          if (_selecting)
            BrickButton(
              label: all ? l10n.editingClearSelection : l10n.editingSelectAll,
              variant: BrickButtonVariant.quiet,
              size: BrickButtonSize.small,
              onPressed: () => setState(
                () => _chosen = all ? {} : {for (final p in pages) p.id},
              ),
            ),
          BrickButton(
            label: _selecting ? l10n.editingDone : l10n.editingSelect,
            variant: BrickButtonVariant.quiet,
            size: BrickButtonSize.small,
            onPressed: pages.isEmpty
                ? null
                : _selecting
                ? _leave
                : () => setState(() => _selecting = true),
          ),
        ],
        body: Column(
          children: [
            Expanded(
              child: BrickAsyncView<DocumentDetail>(
                state: switch (detail) {
                  AsyncData(value: Ok(:final value)) => BrickLoaded(value),
                  AsyncData(value: Err(:final failure)) => BrickLoadFailed(
                    failure,
                  ),
                  AsyncError() => const BrickLoadFailed(
                    DocumentUnexpected('app'),
                  ),
                  AsyncLoading() => const BrickLoading(),
                },
                isEmpty: (value) => value.pages.isEmpty,
                data: (_, value) => PageGrid(
                  pages: value.pages,
                  chosen: chosen,
                  selecting: _selecting,
                  onOpen: (page) => context.push(
                    AppRoutes.reviewLocation(
                      widget.documentId,
                      pageId: page.id,
                    ),
                  ),
                  onToggle: (page) => _toggle(page.id),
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
                ),
              ),
            ),
            EditUndoBar(documentId: widget.documentId, failuresOnly: true),
            if (_selecting)
              SelectionBar(
                actions: PageGridActions(
                  context: context,
                  ref: ref,
                  documentId: widget.documentId,
                  pages: pages,
                  chosen: chosen,
                  onDeleted: _leave,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
