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
class SignPage {
  const new({required this.bytes, required this.width, required this.height});

  final Uint8List bytes;
  final int width;
  final int height;

  double get aspect => height / width;
}
