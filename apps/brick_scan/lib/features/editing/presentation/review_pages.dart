import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ReviewPaper extends ConsumerWidget {
  const new({
    required this.page,
    required this.onTap,
    this.plain = false,
    this.onRemove,
    super.key,
  });

  final ScanPage page;
  final VoidCallback onTap;
  final bool plain;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final onRemove = this.onRemove;
    final preview = plain
        ? ref.watch(pageWithoutLookProvider(page))
        : ref.watch(pagePreviewProvider(page));
    final ratio = page.height == 0 ? 3 / 4 : page.width / page.height;
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Center(
        child: AspectRatio(
          aspectRatio: ratio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                image: true,
                button: true,
                label: AppLocalizations.of(context).reviewEditPage,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: onTap,
                  child: AnimatedSwitcher(
                    duration: tokens.motion.standard,
                    child: DecoratedBox(
                      key: ValueKey((page.id, page.look, plain)),
                      decoration: BoxDecoration(
                        color: colors.surfaceRaised,
                        borderRadius: tokens.radius.small,
                        boxShadow: [
                          BoxShadow(
                            color: colors.scrim.withValues(alpha: 0.16),
                            blurRadius: tokens.spacing.lg,
                            offset: Offset(0, tokens.spacing.sm),
                          ),
                        ],
                        image: switch (preview) {
                          AsyncData(value: Ok(:final value)) => DecorationImage(
                            image: MemoryImage(value),
                            fit: BoxFit.contain,
                          ),
                          _ => null,
                        },
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              if (onRemove != null)
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  child: BrickIconButton(
                    icon: Icons.delete_outline_rounded,
                    label: AppLocalizations.of(context)
                        .saveScanRemovePage(page.position + 1),
                    onPressed: onRemove,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReviewStrip extends StatelessWidget {
  const new({
    required this.pages,
    required this.selected,
    required this.onOpen,
    super.key,
  });

  final List<ScanPage> pages;
  final ScanPage selected;
  final ValueChanged<ScanPage> onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return SizedBox(
      height: tokens.spacing.gridTile,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.md,
          vertical: tokens.spacing.xs,
        ),
        itemCount: pages.length,
        separatorBuilder: (_, _) => SizedBox(width: tokens.spacing.sm),
        itemBuilder: (_, index) => _StripTile(
          key: ValueKey(pages[index].id),
          page: pages[index],
          selected: pages[index].id == selected.id,
          onTap: () => onOpen(pages[index]),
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
    super.key,
  });

  final ScanPage page;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.brick;
    final label = AppLocalizations.of(context).pageLabel(page.position + 1);
    final preview = ref.watch(pagePreviewProvider(page));
    return Semantics(
      button: true,
      selected: selected,
      label: label,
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
            child: BrickMediaTile(
              placeholderIcon: Icons.description_outlined,
              image: switch (preview) {
                AsyncData(value: Ok(:final value)) => MemoryImage(value),
                _ => null,
              },
              caption: label,
            ),
          ),
        ),
      ),
    );
  }
}
