import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:brick_scan/features/feedback/presentation/marks_painter.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

const _narrowest = 0.4;
const _widest = 2.0;

class FeedbackPictureView extends StatelessWidget {
  const new({required this.picture, required this.height, super.key});

  final FeedbackPicture picture;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return ClipRRect(
      borderRadius: tokens.radius.small,
      child: ColoredBox(
        color: tokens.colors.surfaceContainer,
        child: SizedBox(
          height: height,
          width: height * picture.aspectRatio.clamp(_narrowest, _widest),
          child: FittedBox(
            child: SizedBox(
              width: picture.width.toDouble(),
              height: picture.height.toDouble(),
              child: MarkedPicture(picture: picture),
            ),
          ),
        ),
      ),
    );
  }
}

class MarkedPicture extends StatelessWidget {
  const new({required this.picture, this.draft, super.key});

  final FeedbackPicture picture;
  final PictureMark? draft;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.memory(
          picture.bytes,
          fit: BoxFit.fill,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
        IgnorePointer(
          child: CustomPaint(
            painter: MarksPainter(marks: picture.marks, draft: draft),
          ),
        ),
      ],
    );
  }
}
