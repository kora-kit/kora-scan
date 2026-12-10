import 'dart:math' as math;

import 'package:flutter/foundation.dart';

const minSignatureWidth = 0.05;
const nudgeStep = 0.02;
const turnStep = 15.0;
const _fullTurn = 360.0;

@immutable
class SignPlacement {
  const new({
    required this.pageId,
    required this.signatureId,
    required this.inkAspect,
    required this.left,
    required this.top,
    required this.width,
    this.text,
    this.turn = 0,
  });

  factory centred({
    required String pageId,
    required String? signatureId,
    required double inkAspect,
    required double pageAspect,
    String? text,
  }) {
    const width = 0.4;
    final height = width * inkAspect / pageAspect;
    return SignPlacement(
      pageId: pageId,
      signatureId: signatureId,
      text: text,
      inkAspect: inkAspect,
      left: (1 - width) / 2,
      top: (1 - height) / 2,
      width: width,
    ).fittedTo(pageAspect);
  }

  final String pageId;
  final String? signatureId;
  final String? text;
  final double inkAspect;
  final double left;
  final double top;
  final double width;
  final double turn;

  bool get needsDrawing => signatureId == null && text == null;

  double heightOn(double pageAspect) => width * inkAspect / pageAspect;

  SignPlacement fittedTo(double pageAspect) {
    final widest = math.min(1, pageAspect / inkAspect).toDouble();
    final fitted = width
        .clamp(math.min(minSignatureWidth, widest), widest)
        .toDouble();
    final height = fitted * inkAspect / pageAspect;
    return SignPlacement(
      pageId: pageId,
      signatureId: signatureId,
      text: text,
      inkAspect: inkAspect,
      left: left.clamp(0, 1 - fitted).toDouble(),
      top: top.clamp(0, math.max(0, 1 - height)).toDouble(),
      width: fitted,
      turn: turn,
    );
  }

  SignPlacement movedBy(double dx, double dy, double pageAspect) =>
      _with(left: left + dx, top: top + dy).fittedTo(pageAspect);

  SignPlacement resizedBy(double dw, double pageAspect) =>
      _with(width: width + dw).fittedTo(pageAspect);

  SignPlacement onPage(String other) => SignPlacement(
    pageId: other,
    signatureId: signatureId,
    text: text,
    inkAspect: inkAspect,
    left: left,
    top: top,
    width: width,
    turn: turn,
  );

  SignPlacement turnedBy(double degrees) {
    final turned = (turn + degrees) % _fullTurn;
    return _with(turn: turned > _fullTurn / 2 ? turned - _fullTurn : turned);
  }

  SignPlacement _with({
    double? left,
    double? top,
    double? width,
    double? turn,
  }) => SignPlacement(
    pageId: pageId,
    signatureId: signatureId,
    text: text,
    inkAspect: inkAspect,
    left: left ?? this.left,
    top: top ?? this.top,
    width: width ?? this.width,
    turn: turn ?? this.turn,
  );
}
