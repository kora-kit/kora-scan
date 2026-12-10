import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kora_scan/features/documents/domain/page_look.dart';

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
