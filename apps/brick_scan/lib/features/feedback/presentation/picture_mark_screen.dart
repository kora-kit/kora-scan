import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_controller.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_text.dart';
import 'package:brick_scan/features/feedback/presentation/picture_mark_canvas.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const Map<MarkShape, IconData> _shapeIcons = {
  MarkShape.box: Icons.crop_square_rounded,
  MarkShape.arrow: Icons.north_east_rounded,
  MarkShape.highlight: Icons.border_color_outlined,
};

const Map<MarkInk, BrickHue> _inkHues = {
  MarkInk.red: BrickHue.rose,
  MarkInk.amber: BrickHue.amber,
  MarkInk.blue: BrickHue.cobalt,
};

class PictureMarkScreen extends ConsumerStatefulWidget {
  const new({required this.pictureId, super.key});

  final String pictureId;

  @override
  ConsumerState<PictureMarkScreen> createState() => _PictureMarkScreenState();
}

class _PictureMarkScreenState extends ConsumerState<PictureMarkScreen> {
  MarkShape _shape = MarkShape.box;
  MarkInk _ink = MarkInk.red;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final id = widget.pictureId;
    final picture = ref.watch(
      feedbackControllerProvider.select((state) => state.picture(id)),
    );
    final controller = ref.read(feedbackControllerProvider.notifier);
    final marked = picture != null && picture.marks.isNotEmpty;
    return BrickScaffold(
      title: l10n.feedbackMarkTitle,
      actions: [
        BrickIconButton(
          icon: Icons.undo_rounded,
          label: l10n.feedbackMarkUndo,
          onPressed: marked ? () => controller.undoMark(id) : null,
        ),
        BrickIconButton(
          icon: Icons.layers_clear_outlined,
          label: l10n.feedbackMarkClear,
          onPressed: marked ? () => controller.clearMarks(id) : null,
        ),
        BrickIconButton(
          icon: Icons.check_rounded,
          label: l10n.feedbackMarkDone,
          onPressed: context.pop,
        ),
      ],
      body: picture == null
          ? BrickEmptyState(
              icon: Icons.image_not_supported_outlined,
              title: l10n.feedbackMarkMissing,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PictureMarkCanvas(
                    picture: picture,
                    shape: _shape,
                    ink: _ink,
                    argb: tokens.colors.hue(_inkHues[_ink]!).toARGB32(),
                    onDrawn: (mark) => controller.addMark(id, mark),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    child: _MarkTools(
                      shape: _shape,
                      ink: _ink,
                      marks: picture.marks.length,
                      onShape: (shape) => setState(() => _shape = shape),
                      onInk: (ink) => setState(() => _ink = ink),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _MarkTools extends StatelessWidget {
  const new({
    required this.shape,
    required this.ink,
    required this.marks,
    required this.onShape,
    required this.onInk,
  });

  final MarkShape shape;
  final MarkInk ink;
  final int marks;
  final ValueChanged<MarkShape> onShape;
  final ValueChanged<MarkInk> onInk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.feedbackMarkHint} ${l10n.feedbackMarkCount(marks)}',
            style: tokens.typography.footnote.copyWith(
              color: tokens.colors.muted,
            ),
          ),
          SizedBox(height: spacing.xs),
          Semantics(
            container: true,
            label: l10n.feedbackMarkShapes,
            child: Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: [
                for (final choice in MarkShape.values)
                  BrickChip(
                    label: l10n.feedbackShapeName(choice),
                    icon: _shapeIcons[choice],
                    selected: shape == choice,
                    onTap: () => onShape(choice),
                  ),
              ],
            ),
          ),
          SizedBox(height: spacing.xs),
          Semantics(
            container: true,
            label: l10n.feedbackMarkInks,
            child: Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: [
                for (final choice in MarkInk.values)
                  BrickChip(
                    label: l10n.feedbackInkName(choice),
                    icon: Icons.circle,
                    selected: ink == choice,
                    onTap: () => onInk(choice),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
