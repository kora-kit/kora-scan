import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/domain/scan_page.dart';
import 'package:kora_scan/features/documents/presentation/page_look_text.dart';
import 'package:kora_scan/features/documents/presentation/page_preview.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ReviewReorderStrip extends StatelessWidget {
  const new({
    required this.pages,
    required this.current,
    required this.onOpen,
    required this.onMove,
    super.key,
  });

  final List<ScanPage> pages;
  final int current;
  final ValueChanged<int> onOpen;
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    return SizedBox(
      height: tokens.spacing.gridTile + tokens.spacing.lg,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.md,
          vertical: tokens.spacing.xs,
        ),
        itemCount: pages.length,
        onReorderItem: onMove,
        itemBuilder: (_, index) => Padding(
          key: ValueKey(pages[index].id),
          padding: EdgeInsetsDirectional.only(end: tokens.spacing.sm),
          child: _StripTile(
            page: pages[index],
            selected: index == current,
            onTap: () => onOpen(index),
            onEarlier: index > 0 ? () => onMove(index, index - 1) : null,
            onLater: index + 1 < pages.length
                ? () => onMove(index, index + 1)
                : null,
          ),
        ),
      ),
    );
  }
}

class _StripTile extends ConsumerWidget {
  const new({
    required this.page,
    required this.selected,
    required this.onTap,
    required this.onEarlier,
    required this.onLater,
  });

  final ScanPage page;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.kora;
    final l10n = AppLocalizations.of(context);
    final preview = ref.watch(pagePreviewProvider(page));
    final onEarlier = this.onEarlier;
    final onLater = this.onLater;
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.editingPageTile(page.position + 1, l10n.pageLook(page.look)),
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.pageMoveEarlier): ?onEarlier,
        CustomSemanticsAction(label: l10n.pageMoveLater): ?onLater,
      },
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          padding: EdgeInsets.all(tokens.spacing.xxs),
          decoration: BoxDecoration(
            borderRadius: tokens.radius.small,
            border: Border.all(
              color: selected
                  ? tokens.colors.primary
                  : tokens.colors.surfaceContainer,
              width: tokens.spacing.xxs,
            ),
          ),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: KoraMediaTile(
              placeholderIcon: Icons.description_outlined,
              image: switch (preview) {
                AsyncData(value: Ok(:final value)) => MemoryImage(value),
                _ => null,
              },
              badges: [
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: tokens.colors.primary,
                  ),
              ],
              caption: l10n.pageLabel(page.position + 1),
            ),
          ),
        ),
      ),
    );
  }
}
