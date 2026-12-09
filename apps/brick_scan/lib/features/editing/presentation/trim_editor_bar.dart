import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/domain/trim_frame.dart';
import 'package:brick_scan/features/editing/presentation/trim_canvas.dart';
import 'package:brick_scan/features/editing/presentation/trim_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class TrimEditorBar extends StatelessWidget {
  const new({required this.editor, required this.controller, super.key});

  final TrimEditorState editor;
  final TrimEditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final selected = editor.selected;
    final size = editor.page.pageSize;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: tokens.spacing.sm,
        horizontal: tokens.spacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            selected != null
                ? l10n.editingCornerChosen(l10n.trimPartName(selected))
                : l10n.trimHint,
            textAlign: TextAlign.center,
            style: tokens.typography.footnote.copyWith(
              color: tokens.colors.muted,
            ),
          ),
          if (selected != null)
            _NudgePad(part: selected, controller: controller),
          SizedBox(height: tokens.spacing.sm),
          Semantics(
            container: true,
            label: l10n.trimShape,
            child: BrickSegmentedChoice<TrimShape>(
              segments: [
                BrickSegment(
                  value: TrimShape.free,
                  label: l10n.trimShapeFree,
                  icon: Icons.crop_free_rounded,
                ),
                if (size != null)
                  BrickSegment(
                    value: TrimShape.preset,
                    label: l10n.trimShapePreset(l10n.pageSize(size)),
                    icon: Icons.crop_portrait_rounded,
                  ),
                BrickSegment(
                  value: TrimShape.square,
                  label: l10n.trimShapeSquare,
                  icon: Icons.crop_square_rounded,
                ),
              ],
              selected: editor.shape,
              onChanged: controller.shape,
            ),
          ),
          SizedBox(height: tokens.spacing.sm),
          Center(
            child: BrickRoundButton(
              icon: Icons.fullscreen_rounded,
              label: l10n.trimWholePage,
              onPressed: editor.whole ? null : controller.keepWholePage,
            ),
          ),
        ],
      ),
    );
  }
}

class _NudgePad extends StatelessWidget {
  const new({required this.part, required this.controller});

  final TrimPart part;
  final TrimEditorController controller;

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
      label: l10n.trimNudgePad,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (icon, label, direction) in moves)
              BrickIconButton(
                icon: icon,
                label: label,
                onPressed: () => controller.nudge(part, direction),
              ),
          ],
        ),
      ),
    );
  }
}
