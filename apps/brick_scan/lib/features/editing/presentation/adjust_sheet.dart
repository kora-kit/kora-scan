import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/editing/domain/adjust_preview.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';
import 'package:brick_scan/features/editing/presentation/adjust_sliders.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Adjustment pageAdjustment(ScanPage page) =>
    adjustmentOf(page.brightness, page.contrast);

Future<void> commitAdjustment(
  WidgetRef ref, {
  required String documentId,
  required ScanPage page,
  required Adjustment value,
}) async {
  final before = pageAdjustment(page);
  if (before == value) return;
  await ref
      .read(editHistoryProvider(documentId).notifier)
      .apply(AdjustEdit(before: {page.id: before}, after: {page.id: value}));
}

Future<void> adjustEveryPage(
  WidgetRef ref, {
  required String documentId,
  required List<ScanPage> pages,
  required Adjustment value,
}) async {
  final scanned = [
    for (final page in pages)
      if (scannedOnly(page) == null) page,
  ];
  if (scanned.every((page) => pageAdjustment(page) == value)) return;
  await ref
      .read(editHistoryProvider(documentId).notifier)
      .apply(
        AdjustEdit(
          before: {for (final page in scanned) page.id: pageAdjustment(page)},
          after: {for (final page in scanned) page.id: value},
          documentId: documentId,
        ),
      );
}

class AdjustSheet extends ConsumerStatefulWidget {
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
      title: l10n.adjustTitle,
      closeLabel: l10n.editingClose,
      builder: (_) => AdjustSheet(documentId: documentId, pageId: pageId),
    );
  }

  @override
  ConsumerState<AdjustSheet> createState() => _AdjustSheetState();
}

class _AdjustSheetState extends ConsumerState<AdjustSheet> {
  Adjustment? _dragging;
  bool _busy = false;

  Future<void> _run(Future<void> Function() change) async {
    setState(() => _busy = true);
    await change();
    if (mounted) {
      setState(() {
        _busy = false;
        _dragging = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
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
    final stored = pageAdjustment(page);
    final shown = _dragging ?? stored;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AdjustPreview(page: page, stored: stored, shown: shown),
        SizedBox(height: spacing.sm),
        AdjustSliders(
          value: shown,
          onChanged: _busy
              ? null
              : (value) => setState(() => _dragging = value),
          onCommit: _busy
              ? null
              : (value) => _run(
                  () => commitAdjustment(
                    ref,
                    documentId: widget.documentId,
                    page: page,
                    value: value,
                  ),
                ),
        ),
        if (detail.pages.length > 1)
          _EveryPage(detail: detail, value: stored, busy: _busy, run: _run),
      ],
    );
  }
}

class _EveryPage extends ConsumerWidget {
  const new({
    required this.detail,
    required this.value,
    required this.busy,
    required this.run,
  });

  final DocumentDetail detail;
  final Adjustment value;
  final bool busy;
  final Future<void> Function(Future<void> Function() change) run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final differs = detail.pages.any(
      (page) => scannedOnly(page) == null && pageAdjustment(page) != value,
    );
    return BrickButton(
      label: l10n.adjustEveryPage,
      icon: Icons.done_all_rounded,
      variant: BrickButtonVariant.tonal,
      expand: true,
      loading: busy,
      onPressed: busy || !differs
          ? null
          : () => run(
              () => adjustEveryPage(
                ref,
                documentId: detail.document.id,
                pages: detail.pages,
                value: value,
              ),
            ),
    );
  }
}

class _AdjustPreview extends ConsumerWidget {
  const new({required this.page, required this.stored, required this.shown});

  final ScanPage page;
  final Adjustment stored;
  final Adjustment shown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final height = context.brick.spacing.gridTile * 2;
    final bytes = switch (ref.watch(pagePreviewProvider(page))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    return SizedBox(
      height: height,
      child: Semantics(
        image: true,
        label: l10n.adjustPreviewLabel,
        child: bytes == null
            ? const BrickSkeletonRow(showIcon: false)
            : ColorFiltered(
                colorFilter: ColorFilter.matrix(previewMatrix(stored, shown)),
                child: Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
              ),
      ),
    );
  }
}
