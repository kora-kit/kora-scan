import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'captured_page.freezed.dart';

@freezed
abstract class CapturedPage with _$CapturedPage {
  const factory({
    required String fileId,
    required String? folderId,
    required PageCorners? detected,
    required int width,
    required int height,
    required DateTime capturedAt,
  }) = _CapturedPage;
}
