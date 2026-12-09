import 'dart:math' as math;
import 'dart:typed_data';

import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class LookPresetRow extends StatelessWidget {
  const new({required this.editor, required this.onChoose, super.key});

  final LookEditorState editor;
  final ValueChanged<PageLook>? onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final onChoose = this.onChoose;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.lookEditorLooks,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final look in PageLook.values)
              Padding(
                padding: EdgeInsetsDirectional.only(end: spacing.sm),
                child: LookPresetTile(
                  name: l10n.pageLook(look),
                  thumbnail: editor.thumbnails[look],
                  missing: editor.missing.contains(look),
                  selected: editor.look == look,
                  onTap: onChoose == null ? null : () => onChoose(look),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LookPresetTile extends StatelessWidget {
  const new({
    required this.name,
    required this.thumbnail,
    required this.missing,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String name;
  final Uint8List? thumbnail;
  final bool missing;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final scaler = MediaQuery.textScalerOf(context);
    final width = math.max(
      spacing.xxxl + spacing.md,
      scaler.scale(spacing.xxxl),
    );
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: BrickPressable(
          semanticLabel: name,
          borderRadius: tokens.radius.control,
          haptic: BrickHapticKind.selection,
          onTap: onTap,
          child: ExcludeSemantics(
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Thumbnail(
                    bytes: thumbnail,
                    missing: missing,
                    selected: selected,
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: tokens.typography.caption.copyWith(
                      color: selected ? colors.primary : colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const new({
    required this.bytes,
    required this.missing,
    required this.selected,
  });

  final Uint8List? bytes;
  final bool missing;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final bytes = this.bytes;
    final broken = Icon(Icons.broken_image_outlined, color: colors.muted);
    return SizedBox(
      height: spacing.xxxl + spacing.lg,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: tokens.radius.shape(
            tokens.radius.control,
            side: BorderSide(
              color: selected ? colors.primary : colors.separator,
              width: selected ? spacing.xxs : spacing.hairline,
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: tokens.radius.control,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (bytes != null)
                Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => broken,
                )
              else if (missing)
                broken
              else
                const BrickSkeleton.block(height: double.infinity),
              if (selected)
                PositionedDirectional(
                  top: spacing.xs,
                  end: spacing.xs,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: colors.primary,
                      shape: const CircleBorder(),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: spacing.md,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
