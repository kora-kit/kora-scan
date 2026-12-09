import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/export/presentation/page_thumb.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PagePickerSheet extends StatelessWidget {
  const new({required this.pages, super.key});

  final List<ScanPage> pages;

  static Future<String?> show(BuildContext context, List<ScanPage> pages) =>
      BrickBottomSheet.show<String>(
        context: context,
        title: AppLocalizations.of(context).toolsPickPage,
        closeLabel: AppLocalizations.of(context).libraryCancel,
        builder: (_) => PagePickerSheet(pages: pages),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = {
      for (final (index, page) in pages.indexed) page.id: index + 1,
    };
    return BrickTileGrid<ScanPage>(
      items: pages,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      aspectRatio: 3 / 4,
      keyOf: (page) => page.id,
      labelOf: (page) => l10n.toolsPickPageLabel(numbers[page.id] ?? 0),
      onOpen: (page) => Navigator.of(context).pop(page.id),
      tileBuilder: (context, page) =>
          _PageTile(pageId: page.id, number: numbers[page.id] ?? 0),
    );
  }
}

class _PageTile extends ConsumerWidget {
  const new({required this.pageId, required this.number});

  final String pageId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(toolPageImageProvider(pageId, thumbSide)).value;
    return BrickMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: bytes == null ? null : MemoryImage(bytes),
      caption: '$number',
    );
  }
}
