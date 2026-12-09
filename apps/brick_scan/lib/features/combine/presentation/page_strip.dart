import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/export/presentation/page_thumb.dart';
import 'package:brick_scan/features/export/presentation/page_viewer_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

List<ScanPage> watchPages(WidgetRef ref, String documentId) =>
    switch (ref.watch(documentControllerProvider(documentId))) {
      AsyncData(value: Ok(:final value)) => value.pages,
      _ => const [],
    };

class PageStrip extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.title,
    required this.pageCount,
    this.onChoose,
    super.key,
  });

  final String documentId;
  final String title;
  final int pageCount;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final pages = watchPages(ref, documentId);
    final shown = pages.isEmpty ? pageCount : pages.length;
    return SizedBox(
      height: spacing.gridTile,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: shown,
        separatorBuilder: (_, _) => SizedBox(width: spacing.sm),
        itemBuilder: (context, index) => pages.isEmpty
            ? const AspectRatio(aspectRatio: 3 / 4, child: BrickSkeleton())
            : PageThumb(
                pageId: pages[index].id,
                label: l10n.exportPageOfDocument(index + 1, title),
                caption: '${index + 1}',
                onTap: () => openDocumentPages(
                  context,
                  pages: pages,
                  title: title,
                  initial: index,
                  onChoose: onChoose,
                ),
              ),
      ),
    );
  }
}

Future<void> openDocumentPages(
  BuildContext context, {
  required List<ScanPage> pages,
  required String title,
  required int initial,
  VoidCallback? onChoose,
}) async {
  final l10n = AppLocalizations.of(context);
  final chosen = await PageViewerSheet.show(
    context,
    title: title,
    initial: initial,
    chooseLabel: onChoose == null
        ? null
        : l10n.exportMergeChooseDocument(title),
    pages: [
      for (final (index, page) in pages.indexed)
        (pageId: page.id, label: l10n.exportPageOfDocument(index + 1, title)),
    ],
  );
  if (chosen) onChoose?.call();
}
