import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/presentation/markup_canvas.dart';
import 'package:brick_scan/features/markup/presentation/markup_controller.dart';
import 'package:brick_scan/features/markup/presentation/markup_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const Map<MarkTool, IconData> _toolIcons = {
  MarkTool.highlight: Icons.border_color_outlined,
  MarkTool.pen: Icons.edit_outlined,
  MarkTool.note: Icons.sticky_note_2_outlined,
  MarkTool.move: Icons.open_with,
  MarkTool.remove: Icons.backspace_outlined,
};

class MarkupToolbar extends ConsumerWidget {
  const new({required this.pageId, super.key});

  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = markupControllerProvider(pageId);
    final markup = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final spacing = context.brick.spacing;
    final chosen = markup.chosen;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChipRow(
          label: l10n.markupToolsLabel,
          children: [
            for (final tool in MarkTool.values)
              BrickChip(
                label: l10n.markTool(tool),
                icon: _toolIcons[tool],
                selected: markup.tool == tool,
                onTap: markup.hidden ? null : () => controller.useTool(tool),
              ),
          ],
        ),
        if (!markup.hidden && (markup.draws || markup.tool == MarkTool.note))
          _ChipRow(
            label: l10n.markupColoursLabel,
            children: [
              for (final colour in markup.choices)
                BrickChip(
                  label: l10n.markColour(colour.name),
                  selected: markup.colour == colour.name,
                  onTap: () => controller.useColour(colour.name),
                ),
            ],
          ),
        if (!markup.hidden && markup.draws)
          _ChipRow(
            label: l10n.markupWidthsLabel,
            children: [
              for (final index in [0, 1, 2])
                BrickChip(
                  label: l10n.markWidth(index),
                  selected: markup.widthIndex == index,
                  onTap: () => controller.useWidth(index),
                ),
            ],
          ),
        if (!markup.hidden && chosen != null)
          _SelectionRow(pageId: pageId, chosen: chosen),
        SizedBox(height: spacing.xs),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.xs,
          children: [
            BrickButton(
              label: l10n.markupUndo,
              icon: Icons.undo,
              variant: BrickButtonVariant.quiet,
              onPressed: markup.canUndo ? controller.undo : null,
            ),
            BrickChip(
              label: l10n.markupHide,
              icon: Icons.visibility_off_outlined,
              selected: markup.hidden,
              onTap: () => controller.setHidden(hidden: !markup.hidden),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChipRow extends StatelessWidget {
  const new({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.xs),
      child: Semantics(
        container: true,
        label: label,
        child: Wrap(
          spacing: spacing.xs,
          runSpacing: spacing.xs,
          children: children,
        ),
      ),
    );
  }
}

class _SelectionRow extends ConsumerWidget {
  const new({required this.pageId, required this.chosen});

  final String pageId;
  final Marking chosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(markupControllerProvider(pageId).notifier);
    final spacing = context.brick.spacing;
    void nudge(double x, double y) =>
        controller.move(chosen.id, (x: x * markNudge, y: y * markNudge));
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.xs),
      child: Semantics(
        container: true,
        label: l10n.markLabel(chosen),
        child: Wrap(
          spacing: spacing.xs,
          runSpacing: spacing.xs,
          children: [
            BrickRoundButton(
              icon: Icons.arrow_back,
              label: l10n.markupNudgeLeft,
              showLabel: false,
              onPressed: () => nudge(-1, 0),
            ),
            BrickRoundButton(
              icon: Icons.arrow_upward,
              label: l10n.markupNudgeUp,
              showLabel: false,
              onPressed: () => nudge(0, -1),
            ),
            BrickRoundButton(
              icon: Icons.arrow_downward,
              label: l10n.markupNudgeDown,
              showLabel: false,
              onPressed: () => nudge(0, 1),
            ),
            BrickRoundButton(
              icon: Icons.arrow_forward,
              label: l10n.markupNudgeRight,
              showLabel: false,
              onPressed: () => nudge(1, 0),
            ),
            if (chosen.kind == MarkingKind.note)
              BrickRoundButton(
                icon: Icons.edit_note,
                label: l10n.markupEdit,
                showLabel: false,
                onPressed: () => openNote(context, controller, chosen),
              ),
            BrickRoundButton(
              icon: Icons.delete_outline,
              label: l10n.markupDelete,
              showLabel: false,
              tone: BrickRoundTone.danger,
              onPressed: () => controller.remove(chosen.id),
            ),
          ],
        ),
      ),
    );
  }
}
