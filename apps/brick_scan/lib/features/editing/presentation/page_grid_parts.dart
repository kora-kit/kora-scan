import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/editing/presentation/page_grid_actions.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PageGrid extends StatelessWidget {
  const new({
    required this.pages,
    required this.chosen,
    required this.selecting,
    required this.onOpen,
    required this.onToggle,
    super.key,
  });

  final List<ScanPage> pages;
  final Set<String> chosen;
  final bool selecting;
  final ValueChanged<ScanPage> onOpen;
  final ValueChanged<ScanPage> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickTileGrid<ScanPage>(
      items: pages,
      keyOf: (page) => page.id,
      labelOf: (page) =>
          l10n.editingPageTile(page.position + 1, l10n.pageLook(page.look)),
      selected: chosen,
      selecting: selecting,
      aspectRatio: 3 / 4,
      onOpen: onOpen,
      onToggle: onToggle,
      tileBuilder: (_, page) => _GridTile(page: page),
    );
  }
}

class _GridTile extends ConsumerWidget {
  const new({required this.page});

  final ScanPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final preview = ref.watch(pagePreviewProvider(page));
    return BrickMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: switch (preview) {
        AsyncData(value: Ok(:final value)) => MemoryImage(value),
        _ => null,
      },
      caption: l10n.pageLabel(page.position + 1),
    );
  }
}

class SelectionBar extends StatelessWidget {
  const new({required this.actions, super.key});

  final PageGridActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final ready = actions.hasChoice;
    final items = [
      (
        Icons.arrow_back_rounded,
        l10n.pageMoveEarlier,
        actions.canMoveEarlier ? actions.moveEarlier : null,
      ),
      (
        Icons.arrow_forward_rounded,
        l10n.pageMoveLater,
        actions.canMoveLater ? actions.moveLater : null,
      ),
      (
        Icons.low_priority_rounded,
        l10n.editingMoveTo,
        ready ? actions.moveTo : null,
      ),
      (
        Icons.rotate_right_rounded,
        l10n.editingTurnRight,
        ready ? actions.turn : null,
      ),
      (
        Icons.delete_outline_rounded,
        l10n.editingDelete,
        ready ? actions.delete : null,
      ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.bar,
        border: Border(top: BorderSide(color: tokens.colors.separator)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.all(tokens.spacing.sm),
          child: Row(
            children: [
              for (final (icon, label, action) in items)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xs),
                  child: _BarButton(
                    icon: icon,
                    label: label,
                    onPressed: action,
                    onTurnChoice: icon == Icons.rotate_right_rounded && ready
                        ? actions.chooseTurn
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.onTurnChoice,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onTurnChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onTurnChoice = this.onTurnChoice;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.editingTurn): ?onTurnChoice,
      },
      child: GestureDetector(
        onLongPress: onTurnChoice,
        child: BrickRoundButton(icon: icon, label: label, onPressed: onPressed),
      ),
    );
  }
}
