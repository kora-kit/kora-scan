import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:brick_scan/features/feedback/domain/mark_drawing.dart';

class UiPictureWorkshop implements PictureWorkshop {
  const new();

  @override
  Future<OpenedPicture?> open(String path) async {
    try {
      final file = File(path);
      if (await file.length() > maxPictureFileBytes) return null;
      final buffer = await ui.ImmutableBuffer.fromUint8List(
        await file.readAsBytes(),
      );
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: _bounded,
      );
      final image = (await codec.getNextFrame()).image;
      final bytes = await _png(image);
      final opened = bytes == null
          ? null
          : (bytes: bytes, width: image.width, height: image.height);
      image.dispose();
      codec.dispose();
      return opened;
    } on Exception {
      return null;
    }
  }

  @override
  Future<Uint8List?> burn(FeedbackPicture picture) async {
    if (picture.marks.isEmpty) return picture.bytes;
    try {
      final codec = await ui.instantiateImageCodec(picture.bytes);
      final image = (await codec.getNextFrame()).image;
      final size = ui.Size(image.width.toDouble(), image.height.toDouble());
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder, ui.Offset.zero & size)
        ..drawImage(image, ui.Offset.zero, ui.Paint());
      drawMarks(canvas, size, picture.marks);
      final drawn = recorder.endRecording();
      final marked = await drawn.toImage(image.width, image.height);
      final bytes = await _png(marked);
      marked.dispose();
      drawn.dispose();
      image.dispose();
      codec.dispose();
      return bytes;
    } on Exception {
      return null;
    }
  }

  static ui.TargetImageSize _bounded(int width, int height) {
    if (width <= maxPictureSide && height <= maxPictureSide) {
      return ui.TargetImageSize(width: width, height: height);
    }
    return width >= height
        ? const ui.TargetImageSize(width: maxPictureSide)
        : const ui.TargetImageSize(height: maxPictureSide);
  }

  static Future<Uint8List?> _png(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
