import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/documents/domain/scan_page.dart';
import 'package:kora_scan/features/export/presentation/page_thumb.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ExportPagesSheet extends StatefulWidget {
  const new({required this.pages, required this.chosen, super.key});

  final List<ScanPage> pages;
  final List<String>? chosen;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<ScanPage> pages,
    required List<String>? chosen,
  }) => KoraBottomSheet.show<List<String>>(
    context: context,
    title: AppLocalizations.of(context).exportPages,
    builder: (_) => ExportPagesSheet(pages: pages, chosen: chosen),
  );

  @override
  State<ExportPagesSheet> createState() => _ExportPagesSheetState();
}

class _ExportPagesSheetState extends State<ExportPagesSheet> {
  late Set<String> _chosen = {
    ...(widget.chosen ?? [for (final page in widget.pages) page.id]),
  };

  void _mark(String id, {required bool select}) => setState(() {
    _chosen = select ? {..._chosen, id} : ({..._chosen}..remove(id));
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final numbers = {
      for (final (index, page) in widget.pages.indexed) page.id: index + 1,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.exportPagesSome(_chosen.length, widget.pages.length),
                style: context.kora.typography.footnote,
              ),
            ),
            KoraButton(
              label: l10n.exportPagesSelectAll,
              size: KoraButtonSize.small,
              variant: KoraButtonVariant.quiet,
              onPressed: () => setState(
                () => _chosen = {for (final page in widget.pages) page.id},
              ),
            ),
            KoraButton(
              label: l10n.exportPagesSelectNone,
              size: KoraButtonSize.small,
              variant: KoraButtonVariant.quiet,
              onPressed: () => setState(() => _chosen = {}),
            ),
          ],
        ),
        SizedBox(height: spacing.sm),
        KoraTileGrid<ScanPage>(
          items: widget.pages,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          aspectRatio: 3 / 4,
          selecting: true,
          keyOf: (page) => page.id,
          selected: _chosen,
          labelOf: (page) => l10n.exportPageCheck(numbers[page.id] ?? 0),
          onToggle: (page) =>
              _mark(page.id, select: !_chosen.contains(page.id)),
          onDragSelect: (page, {required select}) =>
              _mark(page.id, select: select),
          tileBuilder: (context, page) =>
              _PageTile(pageId: page.id, number: numbers[page.id] ?? 0),
        ),
        SizedBox(height: spacing.lg),
        KoraButton(
          label: l10n.exportDone,
          expand: true,
          onPressed: _chosen.isEmpty
              ? null
              : () => Navigator.of(context).pop([
                  for (final page in widget.pages)
                    if (_chosen.contains(page.id)) page.id,
                ]),
        ),
      ],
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
    return KoraMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: bytes == null ? null : MemoryImage(bytes),
      caption: '$number',
    );
  }
}
