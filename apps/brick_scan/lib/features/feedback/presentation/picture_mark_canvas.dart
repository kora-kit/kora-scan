import 'dart:math' as math;

import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_picture_view.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

const _smallestMark = 0.01;

class PictureMarkCanvas extends StatefulWidget {
  const new({
    required this.picture,
    required this.shape,
    required this.ink,
    required this.argb,
    required this.onDrawn,
    super.key,
  });

  final FeedbackPicture picture;
  final MarkShape shape;
  final MarkInk ink;
  final int argb;
  final ValueChanged<PictureMark> onDrawn;

  @override
  State<PictureMarkCanvas> createState() => _PictureMarkCanvasState();
}

class _PictureMarkCanvasState extends State<PictureMarkCanvas> {
  List<MarkSpot> _drawn = const [];

  MarkSpot _at(Offset position, Size size) => (
    x: (position.dx / size.width).clamp(0.0, 1.0),
    y: (position.dy / size.height).clamp(0.0, 1.0),
  );

  void _extend(Offset position, Size size) {
    final spot = _at(position, size);
    final freehand = widget.shape == MarkShape.highlight;
    setState(() {
      _drawn = switch (_drawn) {
        [] => [spot],
        [final first, ...] when !freehand => [first, spot],
        _ when _drawn.length >= maxMarkPoints => [
          ..._drawn.sublist(0, maxMarkPoints - 1),
          spot,
        ],
        _ => [..._drawn, spot],
      };
    });
  }

  PictureMark? get _draft => _drawn.isEmpty
      ? null
      : PictureMark(
          shape: widget.shape,
          ink: widget.ink,
          argb: widget.argb,
          points: _drawn,
        );

  void _finish() {
    final draft = _draft;
    setState(() => _drawn = const []);
    if (draft == null || draft.points.length < 2) return;
    final (first, last) = (draft.points.first, draft.points.last);
    final reach = math.max((last.x - first.x).abs(), (last.y - first.y).abs());
    if (draft.shape != MarkShape.highlight && reach < _smallestMark) return;
    widget.onDrawn(draft);
  }

  @override
  Widget build(BuildContext context) {
    final picture = widget.picture;
    final gap = context.brick.spacing.sm;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math
            .max(
              0,
              math.min(
                (constraints.maxWidth - gap) / picture.width,
                (constraints.maxHeight - gap) / picture.height,
              ),
            )
            .toDouble();
        final size = Size(picture.width * scale, picture.height * scale);
        return Center(
          child: SizedBox.fromSize(
            size: size,
            child: Semantics(
              image: true,
              label: AppLocalizations.of(context).feedbackMarkCanvas,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) => _extend(details.localPosition, size),
                onPanUpdate: (details) => _extend(details.localPosition, size),
                onPanEnd: (_) => _finish(),
                onPanCancel: () => setState(() => _drawn = const []),
                child: MarkedPicture(picture: picture, draft: _draft),
              ),
            ),
          ),
        );
      },
    );
  }
}
