import 'dart:typed_data';

import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'look_preview.freezed.dart';

typedef LookAdjustment = ({int brightness, int contrast});

@freezed
abstract class LookPreview with _$LookPreview {
  const factory({
    required PageLook look,
    required Uint8List image,
    LookAdjustment? adjustment,
    int? inkThreshold,
  }) = _LookPreview;
}
