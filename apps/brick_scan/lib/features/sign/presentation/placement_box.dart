import 'dart:math' as math;

import 'package:brick_scan/features/sign/domain/sign_placement.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

class PlacementBox extends StatelessWidget {
  const new({
    required this.placement,
    required this.ink,
    required this.selected,
    required this.pageSize,
    required this.onSelect,
    required this.onMove,
    required this.onResize,
    required this.onTurn,
    super.key,
  });

  final SignPlacement placement;
  final ImageProvider? ink;
  final bool selected;
  final Size pageSize;
  final VoidCallback onSelect;
  final void Function(double dx, double dy) onMove;
  final ValueChanged<double> onResize;
  final ValueChanged<double> onTurn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final ink = this.ink;
    return Semantics(
      label: l10n.signPlacementLabel,
      selected: selected,
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.signMoveLeft): () =>
            onMove(-nudgeStep, 0),
        CustomSemanticsAction(label: l10n.signMoveRight): () =>
            onMove(nudgeStep, 0),
        CustomSemanticsAction(label: l10n.signMoveUp): () =>
            onMove(0, -nudgeStep),
        CustomSemanticsAction(label: l10n.signMoveDown): () =>
            onMove(0, nudgeStep),
        CustomSemanticsAction(label: l10n.signLarger): () =>
            onResize(nudgeStep),
        CustomSemanticsAction(label: l10n.signSmaller): () =>
            onResize(-nudgeStep),
        CustomSemanticsAction(label: l10n.exportTurnLeft): () =>
            onTurn(-turnStep),
        CustomSemanticsAction(label: l10n.exportTurnRight): () =>
            onTurn(turnStep),
      },
      value: placement.turn == 0
          ? null
          : l10n.exportTurned(placement.turn.round()),
      child: Transform.rotate(
        angle: placement.turn * math.pi / 180,
        child: GestureDetector(
          onTap: onSelect,
          onPanUpdate: (details) => onMove(
            details.delta.dx / pageSize.width,
            details.delta.dy / pageSize.height,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: selected ? tokens.colors.primary : tokens.colors.outline,
                width: tokens.spacing.xxs,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                if (ink != null)
                  Image(
                    image: ink,
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                if (selected) ...[
                  _ResizeGrip(onResize: (dx) => onResize(dx / pageSize.width)),
                  _TurnGrip(
                    onTurn: (dx) => onTurn(
                      dx /
                          (placement.heightOn(pageSize.aspectRatio) *
                                  pageSize.height /
                                  2 +
                              tokens.spacing.minTapTarget) *
                          180 /
                          math.pi,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResizeGrip extends StatelessWidget {
  const new({required this.onResize});

  final ValueChanged<double> onResize;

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
          onPanUpdate: (details) => onResize(details.delta.dx),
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

class _TurnGrip extends StatelessWidget {
  const new({required this.onTurn});

  final ValueChanged<double> onTurn;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final size = tokens.spacing.minTapTarget;
    return Positioned(
      left: -size / 2,
      top: -size / 2,
      width: size,
      height: size,
      child: ExcludeSemantics(
        child: GestureDetector(
          onPanUpdate: (details) => onTurn(details.delta.dx),
          child: Center(
            child: Icon(
              Icons.rotate_right_rounded,
              color: tokens.colors.primary,
              size: tokens.spacing.lg,
            ),
          ),
        ),
      ),
    );
  }
}
