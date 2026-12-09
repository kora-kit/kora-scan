import 'package:brick_scan/features/documents/domain/page_card.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_page.freezed.dart';

@freezed
abstract class ScanPage with _$ScanPage {
  const factory({
    required String id,
    required int position,
    required int width,
    required int height,
    required PageCorners? corners,
    required PageLook look,
    required int quarterTurns,
    @Default(false) bool fromPdf,
    @Default(false) bool erased,
    @Default(false) bool flattened,
    PageSize? pageSize,
    PageCard? card,
    @Default(0) int brightness,
    @Default(0) int contrast,
    PageTrim? trim,
  }) = _ScanPage;
}
