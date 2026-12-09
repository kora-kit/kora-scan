import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:flutter/foundation.dart';

enum PhotoSource { camera, image }

@immutable
class InkRegion {
  const new({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;

  double get height => bottom - top;

  InkRegion trimmed({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) => InkRegion(
    left: this.left + width * left,
    top: this.top + height * top,
    right: this.right - width * right,
    bottom: this.bottom - height * bottom,
  );

  @override
  bool operator ==(Object other) =>
      other is InkRegion &&
      other.left == left &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);
}

@immutable
class PhotoLift {
  const new({
    required this.path,
    required this.strength,
    required this.ink,
    this.region,
  });

  final String path;
  final double strength;
  final InkColour ink;
  final InkRegion? region;

  @override
  bool operator ==(Object other) =>
      other is PhotoLift &&
      other.path == path &&
      other.strength == strength &&
      other.ink == ink &&
      other.region == region;

  @override
  int get hashCode => Object.hash(path, strength, ink, region);
}

@immutable
class LiftedSignature {
  const new({
    required this.ink,
    required this.width,
    required this.height,
    required this.region,
  });

  final Uint8List ink;
  final int width;
  final int height;
  final InkRegion region;

  double get aspect => height / width;
}
