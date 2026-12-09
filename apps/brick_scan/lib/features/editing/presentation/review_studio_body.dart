import 'dart:async';

import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/edit_undo_bar.dart';
import 'package:brick_scan/features/editing/presentation/history_buttons.dart';
import 'package:brick_scan/features/editing/presentation/review_actions.dart';
import 'package:brick_scan/features/editing/presentation/review_pages.dart';
import 'package:brick_scan/features/editing/presentation/review_strip.dart';
import 'package:brick_scan/features/editing/presentation/review_toolbar.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ReviewStudioBody extends ConsumerStatefulWidget {
  const new({required this.detail, this.initialPageId, super.key});

  final DocumentDetail detail;
  final String? initialPageId;

  @override
  ConsumerState<ReviewStudioBody> createState() => _ReviewStudioBodyState();
}

class _ReviewStudioBodyState extends ConsumerState<ReviewStudioBody> {
  late final PageController _carousel;
  late int _index;

  List<ScanPage> get _pages => widget.detail.pages;

  String get _documentId => widget.detail.document.id;

  ScanPage get _page => _pages[_index.clamp(0, _pages.length - 1)];

  @override
  void initState() {
    super.initState();
    final start = _pages.indexWhere((p) => p.id == widget.initialPageId);
    _index = start < 0 ? _pages.length - 1 : start;
    _carousel = PageController(initialPage: _index);
  }

  @override
  void didUpdateWidget(ReviewStudioBody old) {
    super.didUpdateWidget(old);
    if (_index >= _pages.length) _go(_pages.length - 1);
  }

  @override
  void dispose() {
    _carousel.dispose();
    super.dispose();
  }

  void _go(int index) {
    final target = index.clamp(0, _pages.length - 1);
    setState(() => _index = target);
    if (_carousel.hasClients && _carousel.page?.round() != target) {
      _carousel.jumpToPage(target);
    }
  }

  void _follow(PageEdit? edit) {
    final ids = edit?.pageIds ?? const <String>[];
    final at = _pages.indexWhere((p) => ids.contains(p.id));
    if (at >= 0) _go(at);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(editHistoryProvider(_documentId), (before, after) {
      if (after.step != EditStep.done && after.serial != before?.serial) {
        _follow(after.latest);
      }
    });
    final page = _page;
    final actions = ReviewActions(
      context: context,
      ref: ref,
      documentId: _documentId,
      pages: _pages,
    );
    return HistoryKeys(
      documentId: _documentId,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _go(_index - 1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _go(_index + 1),
          const SingleActivator(LogicalKeyboardKey.delete): () =>
              actions.run(StudioAction.delete, page),
        },
        child: Focus(
          autofocus: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  label: l10n.editingPageAnnounce(
                    _index + 1,
                    _pages.length,
                    l10n.pageLook(page.look),
                  ),
                  customSemanticsActions: {
                    if (_index > 0)
                      CustomSemanticsAction(
                        label: l10n.editingPreviousPage,
                      ): () =>
                          _go(_index - 1),
                    if (_index + 1 < _pages.length)
                      CustomSemanticsAction(label: l10n.editingNextPage): () =>
                          _go(_index + 1),
                  },
                  child: PageView.builder(
                    controller: _carousel,
                    itemCount: _pages.length,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (_, index) => ReviewPaper(
                      page: _pages[index],
                      onTap: () => unawaited(actions.more(_pages[index])),
                    ),
                  ),
                ),
              ),
              _PageMeta(page: page, count: _pages.length),
              if (_pages.length > 1)
                ReviewReorderStrip(
                  pages: _pages,
                  current: _index,
                  onOpen: _go,
                  onMove: (from, to) => unawaited(actions.move(from, to)),
                ),
              EditUndoBar(documentId: _documentId),
              ReviewToolbar(
                page: page,
                onAction: (action) => unawaited(actions.run(action, page)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageMeta extends StatelessWidget {
  const new({required this.page, required this.count});

  final ScanPage page;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: tokens.spacing.xs,
        horizontal: tokens.spacing.md,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: tokens.spacing.xs,
        runSpacing: tokens.spacing.xxs,
        children: [
          BrickBadge(label: l10n.reviewPageOf(page.position + 1, count)),
          BrickBadge(
            label: l10n.pageLook(page.look),
            tone: BrickBadgeTone.info,
          ),
          if (page.flattened)
            BrickBadge(
              label: l10n.flattenAfterLabel,
              icon: Icons.waves_outlined,
            ),
          if (page.fromPdf)
            BrickBadge(label: l10n.editingPdfNote, icon: Icons.info_outline),
        ],
      ),
    );
  }
}
