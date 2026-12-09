import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/export/presentation/page_viewer_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

List<SplitPart> titledParts(
  List<PageRange> ranges,
  String title,
  AppLocalizations l10n,
) => [
  for (final range in ranges)
    (
      range: range,
      title: fitTitle(
        title,
        (base) => range.first == range.last
            ? l10n.exportSplitPartPage(base, range.first)
            : l10n.exportSplitPartPages(base, range.first, range.last),
      ),
    ),
];

class SplitResults extends StatelessWidget {
  const new({
    required this.parts,
    required this.pages,
    required this.unordered,
    super.key,
  });

  final List<SplitPart> parts;
  final List<ScanPage> pages;
  final bool unordered;

  Future<void> _preview(BuildContext context, SplitPart part, int number) {
    final l10n = AppLocalizations.of(context);
    final range = part.range;
    return PageViewerSheet.show(
      context,
      title: part.title,
      initial: 0,
      pages: [
        for (var page = range.first; page <= range.last; page++)
          (
            pageId: pages[page - 1].id,
            label: l10n.exportSplitPreviewPage(page, number),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (unordered) {
      return BrickStatusBanner(
        message: l10n.exportSplitGroupGap,
        tone: BrickTone.warning,
      );
    }
    if (parts.isEmpty) {
      return BrickEmptyState(
        icon: Icons.call_split_rounded,
        title: l10n.exportSplitEmpty,
      );
    }
    return BrickListSection(
      header: l10n.exportSplitResultHeader(parts.length),
      children: [
        for (final (index, part) in parts.indexed)
          BrickListItem(
            title: part.title,
            subtitle: l10n.exportSplitResultRow(
              index + 1,
              part.range.last - part.range.first + 1,
              part.range.first,
              part.range.last,
            ),
            icon: Icons.description_outlined,
            onTap: () => _preview(context, part, index + 1),
          ),
      ],
    );
  }
}
