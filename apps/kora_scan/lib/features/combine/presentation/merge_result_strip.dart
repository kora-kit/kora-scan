import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/combine/presentation/page_strip.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/export/presentation/page_thumb.dart';
import 'package:kora_scan/features/export/presentation/page_viewer_sheet.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class MergeResultStrip extends ConsumerWidget {
  const new({required this.documents, super.key});

  final List<ScanDocument> documents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final pages = [
      for (final document in documents)
        for (final page in watchPages(ref, document.id)) page.id,
    ];
    final total = documents.fold(0, (sum, d) => sum + d.pageCount);
    final viewed = [
      for (final (index, id) in pages.indexed)
        (pageId: id, label: l10n.exportMergedPage(index + 1, total)),
    ];
    return Semantics(
      container: true,
      label: l10n.exportMergedPages(total),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KoraSectionHeader(
            eyebrow: l10n.exportMergePreviewEyebrow,
            title: l10n.exportMergedPages(total),
          ),
          SizedBox(
            height: spacing.gridTile,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: viewed.length,
              separatorBuilder: (_, _) => SizedBox(width: spacing.sm),
              itemBuilder: (context, index) => PageThumb(
                key: ValueKey(viewed[index].pageId),
                pageId: viewed[index].pageId,
                label: viewed[index].label,
                caption: '${index + 1}',
                onTap: () => PageViewerSheet.show(
                  context,
                  title: l10n.exportMergedPages(total),
                  pages: viewed,
                  initial: index,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
