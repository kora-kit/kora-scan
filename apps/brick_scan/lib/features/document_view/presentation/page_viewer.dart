import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/page_tool.dart';
import 'package:brick_scan/features/document_view/presentation/find_bar.dart';
import 'package:brick_scan/features/document_view/presentation/page_menus.dart';
import 'package:brick_scan/features/document_view/presentation/page_tool_links.dart';
import 'package:brick_scan/features/document_view/presentation/undo_bar.dart';
import 'package:brick_scan/features/document_view/presentation/viewer_bars.dart';
import 'package:brick_scan/features/document_view/presentation/viewer_page.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/text/presentation/found_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PageViewer extends ConsumerStatefulWidget {
  const new({required this.detail, this.pageId, this.find, super.key});

  final DocumentDetail detail;
  final String? pageId;
  final String? find;

  @override
  ConsumerState<PageViewer> createState() => _PageViewerState();
}

class _PageViewerState extends ConsumerState<PageViewer> {
  late int _index = _start();
  late final _pages = PageController(initialPage: _index);
  late final _query = TextEditingController(text: widget.find ?? '');
  late bool _finding = widget.find != null;
  bool _chrome = true;
  bool _zoomed = false;
  int _focused = 0;

  int _start() {
    final at = widget.detail.pages.indexWhere((p) => p.id == widget.pageId);
    return at < 0 ? 0 : at;
  }

  @override
  void dispose() {
    _pages.dispose();
    _query.dispose();
    super.dispose();
  }

  int get _count => widget.detail.pages.length;

  void _go(int index) {
    if (index < 0 || index >= _count) return;
    _pages.jumpToPage(index);
  }

  List<FoundMatch> _matches() {
    final query = _query.text.trim();
    if (!_finding || query.isEmpty) return const [];
    return switch (ref.watch(
      foundMatchesProvider(widget.detail.document.id, query),
    )) {
      AsyncData(value: Ok(:final value)) => value,
      _ => const [],
    };
  }

  void _step(List<FoundMatch> matches, int by) {
    if (matches.isEmpty) return;
    final next = (_focused + by) % matches.length;
    setState(() => _focused = next);
    _go(matches[next].page.position);
  }

  Future<void> _tool(PageTool tool) => runPageTool(
    context,
    ref,
    tool,
    document: widget.detail.document,
    page: widget.detail.pages[_index],
    pageCount: _count,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = widget.detail.pages;
    final matches = _matches();
    final focused = matches.isEmpty ? null : matches[_focused % matches.length];
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _go(_index + 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _go(_index - 1),
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            setState(() => _finding = true),
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
            setState(() => _finding = true),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            if (_finding)
              FindBar(
                controller: _query,
                found: matches.length,
                focused: matches.isEmpty ? 0 : _focused % matches.length,
                searching: false,
                onChanged: (_) => setState(() => _focused = 0),
                onStep: (by) => _step(matches, by),
                onClose: () => setState(() => _finding = false),
              )
            else if (_chrome)
              ViewerTopBar(
                counter: l10n.documentPageOf(_index + 1, _count),
                onCounter: () async {
                  final index = await showGoToPage(context, _count);
                  if (index != null) _go(index);
                },
                onFind: () => setState(() => _finding = true),
                onMore: () async {
                  final tool = await showPageMenu(context, pages[_index]);
                  if (tool != null && mounted) await _tool(tool);
                },
              ),
            UndoBar(documentId: widget.detail.document.id),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                onPageChanged: (index) => setState(() {
                  _index = index;
                  _zoomed = false;
                }),
                itemCount: _count,
                itemBuilder: (_, index) => ViewerPage(
                  key: ValueKey(pages[index].id),
                  page: pages[index],
                  count: _count,
                  matches: [
                    for (final match in matches)
                      if (match.page.id == pages[index].id) match.line,
                  ],
                  focused: focused?.line,
                  onZoomed: (zoomed) => setState(() => _zoomed = zoomed),
                  onTap: () => setState(() => _chrome = !_chrome),
                ),
              ),
            ),
            if (_chrome)
              ViewerBottomBar(
                onTool: _tool,
                onPrevious: _index > 0 ? () => _go(_index - 1) : null,
                onNext: _index < _count - 1 ? () => _go(_index + 1) : null,
              ),
          ],
        ),
      ),
    );
  }
}
