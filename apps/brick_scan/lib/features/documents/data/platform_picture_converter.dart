import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/features/documents/domain/picture_converter.dart';

const maxConvertedBytes = 50000000;
const maxConvertedPixels = 100000000;
const maxConvertedSide = 6000;
const _headLength = 12;
const _folderPrefix = 'brick_scan_picture_';
const _fileName = 'picture.png';

Future<Uint8List?> pictureAsPng(Uint8List bytes) async {
  final buffer = await ImmutableBuffer.fromUint8List(bytes);
  final descriptor = await ImageDescriptor.encoded(buffer);
  try {
    final width = descriptor.width;
    final height = descriptor.height;
    if (width <= 0 || height <= 0) return null;
    if (width * height > maxConvertedPixels) return null;
    final longest = width > height ? width : height;
    final scale = longest > maxConvertedSide ? maxConvertedSide / longest : 1.0;
    final codec = await descriptor.instantiateCodec(
      targetWidth: (width * scale).round().clamp(1, maxConvertedSide),
      targetHeight: (height * scale).round().clamp(1, maxConvertedSide),
    );
    try {
      final frame = await codec.getNextFrame();
      try {
        final data = await frame.image.toByteData(format: ImageByteFormat.png);
        return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  } finally {
    descriptor.dispose();
    buffer.dispose();
  }
}

class PlatformPictureConverter implements PictureConverter {
  const new();

  @override
  Future<ReadablePicture> readable(String path) async {
    try {
      final file = File(path);
      if (await file.length() > maxConvertedBytes) return ReadablePicture(path);
      final head = await file
          .openRead(0, _headLength)
          .expand((b) => b)
          .toList();
      if (!isHeifHeader(head)) return ReadablePicture(path);
      final png = await pictureAsPng(await file.readAsBytes());
      if (png == null) return ReadablePicture(path);
      final folder = await Directory.systemTemp.createTemp(_folderPrefix);
      final made = File('${folder.path}${Platform.pathSeparator}$_fileName');
      await made.writeAsBytes(png, flush: true);
      return ReadablePicture(made.path, converted: true);
    } on Exception {
      return ReadablePicture(path);
    }
  }

  @override
  Future<void> release(ReadablePicture picture) async {
    if (!picture.converted) return;
    try {
      await File(picture.path).parent.delete(recursive: true);
    } on FileSystemException {
      return;
    }
  }
}
