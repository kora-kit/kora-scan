import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/every_page_run.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LooksSheet extends ConsumerStatefulWidget {
  const new({required this.documentId, required this.pageId, super.key});

  final String documentId;
  final String pageId;

  static Future<void> show(
    BuildContext context, {
    required String documentId,
    required String pageId,
  }) {
    final l10n = AppLocalizations.of(context);
    return BrickBottomSheet.show<void>(
      context: context,
      title: l10n.editingLooksTitle,
      closeLabel: l10n.editingClose,
      builder: (_) => LooksSheet(documentId: documentId, pageId: pageId),
    );
  }

  @override
  ConsumerState<LooksSheet> createState() => _LooksSheetState();
}

class _LooksSheetState extends ConsumerState<LooksSheet> {
  bool _running = false;
  bool _stopping = false;
  int _done = 0;

  EditHistory get _history =>
      ref.read(editHistoryProvider(widget.documentId).notifier);

  Future<void> _choose(DocumentDetail detail, PageLook look) async {
    final page = detail.pages.firstWhere((p) => p.id == widget.pageId);
    if (page.look == look) return;
    await _history.apply(
      LookEdit(before: {page.id: page.look}, after: {page.id: look}),
    );
  }

  Future<void> _everyPage(DocumentDetail detail, PageLook look) async {
    setState(() {
      _running = true;
      _stopping = false;
      _done = 0;
    });
    await _history.applyEach(
      [
        for (final page in detail.pages)
          if (scannedOnly(page) == null && page.look != look)
            LookEdit(before: {page.id: page.look}, after: {page.id: look}),
      ],
      onProgress: (done) => setState(() => _done = done),
      cancelled: () => _stopping,
    );
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = switch (ref.watch(
      documentControllerProvider(widget.documentId),
    )) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final page = detail?.pages.where((p) => p.id == widget.pageId).firstOrNull;
    if (detail == null || page == null) {
      return const BrickSkeletonRow(showIcon: false);
    }
    final others = detail.pages
        .where((p) => scannedOnly(p) == null && p.look != page.look)
        .length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickRadioGroup<PageLook>(
          options: [
            for (final look in PageLook.values)
              BrickRadioOption(value: look, title: l10n.pageLook(look)),
          ],
          value: page.look,
          onChanged: _running ? null : (look) => _choose(detail, look),
        ),
        if (detail.pages.length > 1)
          EveryPageRun(
            label: l10n.editingLookEveryPage,
            total: others,
            done: _done,
            running: _running,
            onStart: others == 0 ? null : () => _everyPage(detail, page.look),
            onStop: () => setState(() => _stopping = true),
          ),
      ],
    );
  }
}
