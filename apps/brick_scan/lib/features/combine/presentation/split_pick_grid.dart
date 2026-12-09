import 'package:brick_scan/features/combine/presentation/split_controller.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/export/presentation/page_thumb.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef _NumberedPage = ({int number, ScanPage page});

class SplitPickGrid extends StatelessWidget {
  const new({
    required this.pages,
    required this.title,
    required this.split,
    required this.onToggle,
    required this.onMark,
    required this.onNewGroup,
    super.key,
  });

  final List<ScanPage> pages;
  final String title;
  final SplitState split;
  final ValueChanged<int> onToggle;
  final void Function(int page, {required bool select}) onMark;
  final VoidCallback onNewGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final numbered = [
      for (final (index, page) in pages.indexed)
        (number: index + 1, page: page),
    ];
    final canStart = split.groups.containsValue(split.currentGroup);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.exportSplitPickHint(split.currentGroup),
                style: context.brick.typography.footnote,
              ),
            ),
            BrickButton(
              label: l10n.exportSplitNewGroup(split.currentGroup + 1),
              icon: Icons.add_rounded,
              size: BrickButtonSize.small,
              variant: BrickButtonVariant.tonal,
              onPressed: canStart ? onNewGroup : null,
            ),
          ],
        ),
        SizedBox(height: spacing.sm),
        BrickTileGrid<_NumberedPage>(
          items: numbered,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          aspectRatio: 3 / 4,
          selecting: true,
          keyOf: (item) => item.number,
          selected: split.groups.keys.toSet(),
          labelOf: (item) => switch (split.groups[item.number]) {
            final group? => l10n.exportSplitPageInGroup(item.number, group),
            null => l10n.exportSplitPageFree(item.number),
          },
          onToggle: (item) => onToggle(item.number),
          onDragSelect: (item, {required select}) =>
              onMark(item.number, select: select),
          tileBuilder: (context, item) => _PickTile(
            pageId: item.page.id,
            number: item.number,
            group: split.groups[item.number],
          ),
        ),
      ],
    );
  }
}

class _PickTile extends ConsumerWidget {
  const new({required this.pageId, required this.number, this.group});

  final String pageId;
  final int number;
  final int? group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bytes = ref.watch(toolPageImageProvider(pageId, thumbSide)).value;
    final group = this.group;
    return BrickMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: bytes == null ? null : MemoryImage(bytes),
      caption: '$number',
      badges: [
        if (group != null)
          BrickBadge(
            label: l10n.exportSplitGroupBadge(group),
            icon: Icons.layers_outlined,
            tone: BrickBadgeTone.info,
          ),
      ],
    );
  }
}
