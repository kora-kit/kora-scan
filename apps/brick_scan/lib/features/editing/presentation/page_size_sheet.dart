import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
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

typedef _Choice = ({PageSize? size});

class PageSizeSheet extends ConsumerStatefulWidget {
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
      title: l10n.editingSizeTitle,
      closeLabel: l10n.editingClose,
      builder: (_) => PageSizeSheet(documentId: documentId, pageId: pageId),
    );
  }

  @override
  ConsumerState<PageSizeSheet> createState() => _PageSizeSheetState();
}

class _PageSizeSheetState extends ConsumerState<PageSizeSheet> {
  bool _running = false;
  bool _stopping = false;
  int _done = 0;

  EditHistory get _history =>
      ref.read(editHistoryProvider(widget.documentId).notifier);

  Future<void> _choose(DocumentDetail detail, PageSize? size) async {
    final page = detail.pages.firstWhere((p) => p.id == widget.pageId);
    if (page.pageSize == size) return;
    await _history.apply(
      SizeEdit(before: {page.id: page.pageSize}, after: {page.id: size}),
    );
  }

  Future<void> _everyPage(DocumentDetail detail, PageSize? size) async {
    setState(() {
      _running = true;
      _stopping = false;
      _done = 0;
    });
    await _history.applyEach(
      [
        for (final page in detail.pages)
          if (plainScanOnly(page) == null && page.pageSize != size)
            SizeEdit(before: {page.id: page.pageSize}, after: {page.id: size}),
      ],
      onProgress: (done) => setState(() => _done = done),
      cancelled: () => _stopping,
    );
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inches = usesInches(Localizations.localeOf(context).countryCode);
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
        .where((p) => plainScanOnly(p) == null && p.pageSize != page.pageSize)
        .length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickRadioGroup<_Choice>(
          options: [
            for (final size in <PageSize?>[null, ...PageSize.values])
              BrickRadioOption(
                value: (size: size),
                title: l10n.pageSize(size),
                subtitle: l10n.paperDetail(size, inches: inches),
              ),
          ],
          value: (size: page.pageSize),
          onChanged: _running ? null : (c) => _choose(detail, c.size),
        ),
        if (detail.pages.length > 1)
          EveryPageRun(
            label: l10n.editingSizeEveryPage,
            total: others,
            done: _done,
            running: _running,
            onStart: others == 0
                ? null
                : () => _everyPage(detail, page.pageSize),
            onStop: () => setState(() => _stopping = true),
          ),
      ],
    );
  }
}

extension on AppLocalizations {
  String paperDetail(PageSize? size, {required bool inches}) {
    if (size == null) return editingSizeAutomaticDetail;
    final (:width, :height) = paperMillimetres(size);
    final w = measure(width, inches: inches);
    final h = measure(height, inches: inches);
    return inches ? editingSizeInches(w, h) : editingSizeMillimetres(w, h);
  }
}
