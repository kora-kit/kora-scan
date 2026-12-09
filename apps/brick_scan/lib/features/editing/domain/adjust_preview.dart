import 'package:brick_scan/features/editing/domain/page_edit.dart';

const adjustmentLimit = 100;
const adjustmentStep = 5;
const Adjustment unchangedAdjustment = (brightness: 0, contrast: 0);
const _middle = 127.5;
const _brightnessSpan = 128.0;

double _gain(int contrast) {
  final share = contrast / adjustmentLimit;
  return share >= 0 ? 1 + 2 * share : 1 + share;
}

double _offset(int brightness) =>
    brightness / adjustmentLimit * _brightnessSpan;

List<double> previewMatrix(Adjustment shown, Adjustment wanted) {
  final shownGain = _gain(shown.contrast);
  final scale = shownGain < 0.01 ? 1.0 : _gain(wanted.contrast) / shownGain;
  final shift =
      _middle +
      _offset(wanted.brightness) -
      scale * (_middle + _offset(shown.brightness));
  return [
    scale,
    0,
    0,
    0,
    shift,
    0,
    scale,
    0,
    0,
    shift,
    0,
    0,
    scale,
    0,
    shift,
    0,
    0,
    0,
    1,
    0,
  ];
}

const _inkSteepness = 20000.0;

List<double> lookMatrix(Adjustment wanted, {int? inkThreshold}) {
  final gain = _gain(wanted.contrast);
  final shift = _middle * (1 - gain) + _offset(wanted.brightness);
  final scale = inkThreshold == null ? gain : gain * _inkSteepness;
  final move = inkThreshold == null
      ? shift
      : (shift - inkThreshold) * _inkSteepness;
  return [
    scale,
    0,
    0,
    0,
    move,
    0,
    scale,
    0,
    0,
    move,
    0,
    0,
    scale,
    0,
    move,
    0,
    0,
    0,
    1,
    0,
  ];
}

int steppedAdjustment(num value) =>
    (value / adjustmentStep).round().clamp(
      -adjustmentLimit ~/ adjustmentStep,
      adjustmentLimit ~/ adjustmentStep,
    ) *
    adjustmentStep;

Adjustment adjustmentOf(int brightness, int contrast) =>
    (brightness: brightness, contrast: contrast);
