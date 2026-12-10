import 'package:kora_scan/features/documents/domain/page_corners.dart';
import 'package:kora_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class CornerEditorBar extends StatelessWidget {
  const new({required this.editor, required this.controller, super.key});

  final CornerEditorState editor;
  final CornerEditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final selected = editor.selected;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            editor.detected == null
                ? l10n.editingNoEdges
                : selected != null
                ? l10n.editingCornerChosen(l10n.cornerName(selected))
                : l10n.editingCornersHint,
            textAlign: TextAlign.center,
            style: tokens.typography.footnote.copyWith(
              color: tokens.colors.muted,
            ),
          ),
          if (selected != null)
            _NudgePad(corner: selected, controller: controller),
          SizedBox(height: tokens.spacing.sm),
          Wrap(
            spacing: tokens.spacing.sm,
            runSpacing: tokens.spacing.sm,
            alignment: WrapAlignment.center,
            children: [
              KoraRoundButton(
                icon: Icons.auto_fix_high_outlined,
                label: l10n.cornerResetDetected,
                onPressed: editor.atDetected
                    ? null
                    : controller.resetToDetected,
              ),
              KoraRoundButton(
                icon: Icons.crop_free_rounded,
                label: l10n.cornerWholeImage,
                onPressed: editor.whole ? null : controller.useWholeImage,
              ),
              KoraRoundButton(
                icon: Icons.rotate_left_rounded,
                label: l10n.editingTurnLeft,
                onPressed: () => controller.turn(3),
              ),
              KoraRoundButton(
                icon: Icons.rotate_right_rounded,
                label: l10n.editingTurnRight,
                onPressed: () => controller.turn(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NudgePad extends StatelessWidget {
  const new({required this.corner, required this.controller});

  final Corner corner;
  final CornerEditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final moves = [
      (Icons.arrow_back_rounded, l10n.cornerMoveLeft, const Offset(-1, 0)),
      (Icons.arrow_upward_rounded, l10n.cornerMoveUp, const Offset(0, -1)),
      (Icons.arrow_downward_rounded, l10n.cornerMoveDown, const Offset(0, 1)),
      (Icons.arrow_forward_rounded, l10n.cornerMoveRight, const Offset(1, 0)),
    ];
    return Semantics(
      container: true,
      label: l10n.editingNudgePad,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (icon, label, direction) in moves)
              KoraIconButton(
                icon: icon,
                label: label,
                onPressed: () =>
                    controller.nudge(corner, direction, CornerStep.small),
              ),
          ],
        ),
      ),
    );
  }
}

extension CornerName on AppLocalizations {
  String cornerName(Corner corner) => switch (corner) {
    Corner.topLeft => cornerTopLeft,
    Corner.topRight => cornerTopRight,
    Corner.bottomRight => cornerBottomRight,
    Corner.bottomLeft => cornerBottomLeft,
  };
}
