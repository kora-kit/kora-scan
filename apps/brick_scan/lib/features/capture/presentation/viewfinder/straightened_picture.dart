import 'dart:typed_data';

import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/page_straightening.dart';
import 'package:material_ui/material_ui.dart';

class StraightenedPicture extends StatelessWidget {
  const new({required this.bytes, required this.page, super.key});

  final Uint8List bytes;
  final CapturedPage page;

  @override
  Widget build(BuildContext context) {
    final picture = Image.memory(
      bytes,
      fit: BoxFit.fill,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    final fractions = page.detectedFractions;
    if (fractions == null) return picture;
    return LayoutBuilder(
      builder: (context, box) {
        final matrix = straightening(fractions, box.biggest);
        if (matrix == null) return picture;
        return ClipRect(
          child: Transform(
            transform: Matrix4.fromFloat64List(matrix),
            child: SizedBox.expand(child: picture),
          ),
        );
      },
    );
  }
}
