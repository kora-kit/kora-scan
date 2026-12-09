import 'package:flutter/foundation.dart';

enum MarkShape { box, arrow, highlight }

enum MarkInk { red, amber, blue }

const maxPictureSide = 1600;
const int maxPictureFileBytes = 25 * 1024 * 1024;
const maxPictureMarks = 40;
const maxMarkPoints = 400;

typedef MarkSpot = ({double x, double y});

typedef OpenedPicture = ({Uint8List bytes, int width, int height});

@immutable
class PictureMark {
  const new({
    required this.shape,
    required this.ink,
    required this.argb,
    required this.points,
  });

  final MarkShape shape;
  final MarkInk ink;
  final int argb;
  final List<MarkSpot> points;
}

@immutable
class FeedbackPicture {
  const new({
    required this.id,
    required this.bytes,
    required this.width,
    required this.height,
    this.marks = const [],
  });

  final String id;
  final Uint8List bytes;
  final int width;
  final int height;
  final List<PictureMark> marks;

  double get aspectRatio => height == 0 ? 1 : width / height;

  FeedbackPicture withMarks(List<PictureMark> marks) => FeedbackPicture(
    id: id,
    bytes: bytes,
    width: width,
    height: height,
    marks: List.unmodifiable(marks),
  );
}

abstract interface class PictureWorkshop {
  Future<OpenedPicture?> open(String path);

  Future<Uint8List?> burn(FeedbackPicture picture);
}
