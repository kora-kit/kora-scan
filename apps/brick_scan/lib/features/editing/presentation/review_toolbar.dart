import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/presentation/page_tool.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

enum StudioAction { crop, look, turn, turnLeft, turnChoice, delete, more }

class ReviewToolbar extends StatelessWidget {
  const new({
    required this.page,
    required this.onAction,
    this.trailing,
    super.key,
  });

  final ScanPage page;
  final ValueChanged<StudioAction> onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final scanned = toolState(PageTool.corners, page) is ToolReady;
    final items = [
      if (scanned) ...[
        (StudioAction.crop, Icons.crop_rounded, l10n.editingCrop),
        (StudioAction.look, Icons.tune_rounded, l10n.editingLook),
      ],
      (StudioAction.turn, Icons.rotate_right_rounded, l10n.editingTurnRight),
      (StudioAction.delete, Icons.delete_outline_rounded, l10n.editingDelete),
      (StudioAction.more, Icons.more_horiz_rounded, l10n.editingMore),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.bar,
        border: Border(top: BorderSide(color: tokens.colors.separator)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.md,
                vertical: tokens.spacing.sm,
              ),
              child: Row(
                children: [
                  for (final (action, icon, label) in items)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacing.xs,
                      ),
                      child: _Tool(
                        icon: icon,
                        label: label,
                        onPressed: () => onAction(action),
                        onTurnLeft: action == StudioAction.turn
                            ? () => onAction(StudioAction.turnLeft)
                            : null,
                        onLongPress: action == StudioAction.turn
                            ? () => onAction(StudioAction.turnChoice)
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (trailing case final trailing?)
            Padding(
              padding: EdgeInsetsDirectional.only(end: tokens.spacing.md),
              child: trailing,
            ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.onTurnLeft,
    required this.onLongPress,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final VoidCallback? onTurnLeft;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onTurnLeft = this.onTurnLeft;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.editingTurnLeft): ?onTurnLeft,
      },
      child: GestureDetector(
        onLongPress: onLongPress,
        child: BrickRoundButton(icon: icon, label: label, onPressed: onPressed),
      ),
    );
  }
}
