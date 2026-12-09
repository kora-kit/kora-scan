import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

class RedactBoxView extends StatelessWidget {
  const new({
    required this.selected,
    required this.pageSize,
    required this.onSelect,
    required this.onMove,
    required this.onResize,
    super.key,
  });

  final bool selected;
  final Size pageSize;
  final VoidCallback onSelect;
  final void Function(double dx, double dy) onMove;
  final void Function(double dw, double dh) onResize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Semantics(
      label: l10n.redactBoxLabel,
      selected: selected,
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.signMoveLeft): () =>
            onMove(-redactNudge, 0),
        CustomSemanticsAction(label: l10n.signMoveRight): () =>
            onMove(redactNudge, 0),
        CustomSemanticsAction(label: l10n.signMoveUp): () =>
            onMove(0, -redactNudge),
        CustomSemanticsAction(label: l10n.signMoveDown): () =>
            onMove(0, redactNudge),
        CustomSemanticsAction(label: l10n.redactWider): () =>
            onResize(redactNudge, 0),
        CustomSemanticsAction(label: l10n.redactNarrower): () =>
            onResize(-redactNudge, 0),
        CustomSemanticsAction(label: l10n.redactTaller): () =>
            onResize(0, redactNudge),
        CustomSemanticsAction(label: l10n.redactShorter): () =>
            onResize(0, -redactNudge),
      },
      child: GestureDetector(
        onTap: onSelect,
        onPanUpdate: (details) => onMove(
          details.delta.dx / pageSize.width,
          details.delta.dy / pageSize.height,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.onSurface,
            border: Border.all(
              color: selected ? tokens.colors.primary : tokens.colors.outline,
              width: tokens.spacing.xxs,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              if (selected)
                _ResizeGrip(
                  onResize: (delta) => onResize(
                    delta.dx / pageSize.width,
                    delta.dy / pageSize.height,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResizeGrip extends StatelessWidget {
  const new({required this.onResize});

  final ValueChanged<Offset> onResize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final size = tokens.spacing.minTapTarget;
    return Positioned(
      right: -size / 2,
      bottom: -size / 2,
      width: size,
      height: size,
      child: ExcludeSemantics(
        child: GestureDetector(
          onPanUpdate: (details) => onResize(details.delta),
          child: Center(
            child: Icon(
              Icons.open_in_full,
              color: tokens.colors.primary,
              size: tokens.spacing.lg,
            ),
          ),
        ),
      ),
    );
  }
}
