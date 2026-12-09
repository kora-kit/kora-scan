import 'package:brick_scan/features/erase/presentation/erase_controller.dart';
import 'package:brick_scan/features/erase/presentation/erase_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EraseToolbar extends ConsumerWidget {
  const new({required this.pageId, super.key});

  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = eraseControllerProvider(pageId);
    final erase = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final spacing = context.brick.spacing;
    if (erase.applied) {
      return Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.xs,
        children: [
          BrickChip(
            label: l10n.eraseShowBefore,
            icon: Icons.compare_outlined,
            selected: erase.showBefore,
            onTap: () => controller.compare(before: !erase.showBefore),
          ),
          BrickButton(
            label: l10n.eraseRepaint,
            icon: Icons.brush_outlined,
            variant: BrickButtonVariant.quiet,
            onPressed: erase.working ? null : controller.repaint,
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Row(
          label: l10n.eraseToolsLabel,
          children: [
            for (final tool in EraseTool.values)
              BrickChip(
                label: l10n.eraseTool(tool),
                icon: tool == EraseTool.paint
                    ? Icons.brush_outlined
                    : Icons.auto_fix_off_outlined,
                selected: erase.tool == tool,
                onTap: () => controller.useTool(tool),
              ),
          ],
        ),
        _Row(
          label: l10n.eraseBrushLabel,
          children: [
            for (final index in [0, 1, 2])
              BrickChip(
                label: l10n.eraseBrush(index),
                selected: erase.brushIndex == index,
                onTap: () => controller.useBrush(index),
              ),
          ],
        ),
        if (erase.boxStroke != null) _BoxRow(pageId: pageId),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.xs,
          children: [
            BrickButton(
              label: l10n.eraseUndo,
              icon: Icons.undo,
              variant: BrickButtonVariant.quiet,
              onPressed: erase.canUndo ? controller.undo : null,
            ),
            BrickButton(
              label: l10n.eraseAddBox,
              icon: Icons.add_box_outlined,
              variant: BrickButtonVariant.quiet,
              onPressed: controller.addBox,
            ),
            BrickButton(
              label: l10n.eraseClear,
              icon: Icons.layers_clear_outlined,
              variant: BrickButtonVariant.quiet,
              onPressed: erase.strokes.isEmpty ? null : controller.clear,
            ),
          ],
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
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

class _BoxRow extends ConsumerWidget {
  const new({required this.pageId});

  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(eraseControllerProvider(pageId).notifier);
    final moves = [
      (Icons.arrow_back, l10n.eraseBoxLeft, () => controller.nudge(-1, 0)),
      (Icons.arrow_upward, l10n.eraseBoxUp, () => controller.nudge(0, -1)),
      (Icons.arrow_downward, l10n.eraseBoxDown, () => controller.nudge(0, 1)),
      (Icons.arrow_forward, l10n.eraseBoxRight, () => controller.nudge(1, 0)),
      (
        Icons.unfold_more,
        l10n.eraseBoxTaller,
        () => controller.grow(thickness: 1),
      ),
      (
        Icons.unfold_less,
        l10n.eraseBoxShorter,
        () => controller.grow(thickness: -1),
      ),
      (
        Icons.open_in_full,
        l10n.eraseBoxWider,
        () => controller.grow(length: 1),
      ),
      (
        Icons.close_fullscreen,
        l10n.eraseBoxNarrower,
        () => controller.grow(length: -1),
      ),
    ];
    return _Row(
      label: l10n.eraseBoxLabel,
      children: [
        for (final (icon, label, act) in moves)
          BrickRoundButton(
            icon: icon,
            label: label,
            showLabel: false,
            onPressed: act,
          ),
      ],
    );
  }
}
