import 'package:flutter/foundation.dart';

const signatureStrokeWidth = 4.0;

typedef InkSample = ({double x, double y, double pressure});

typedef InkStroke = List<InkSample>;

@immutable
class SavedSignature {
  const new({
    required this.id,
    required this.width,
    required this.height,
    required this.createdAt,
  });

  final String id;
  final int width;
  final int height;
  final DateTime createdAt;

  double get aspect => height / width;
}

@immutable
class DrawnSignature {
  const new({
    required this.strokes,
    required this.ink,
    required this.width,
    required this.height,
  });

  final List<InkStroke> strokes;
  final Uint8List ink;
  final int width;
  final int height;

  double get aspect => height / width;
}

const maxStampCharacters = 100;

@immutable
class TextStamp {
  const new({
    required this.text,
    required this.ink,
    required this.width,
    required this.height,
  });

  final String text;
  final Uint8List ink;
  final int width;
  final int height;

  double get aspect => height / width;
}

sealed class PickedSignature {
  const new();
}

final class PickedSaved extends PickedSignature {
  const new(this.signature);

  final SavedSignature signature;
}

final class PickedDrawn extends PickedSignature {
  const new(this.drawn);

  final DrawnSignature drawn;
}

@immutable
class SignPage {
  const new({required this.bytes, required this.width, required this.height});

  final Uint8List bytes;
  final int width;
  final int height;

  double get aspect => height / width;
}
