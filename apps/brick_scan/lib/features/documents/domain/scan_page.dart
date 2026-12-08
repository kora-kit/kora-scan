import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_page.freezed.dart';

@freezed
abstract class ScanPage with _$ScanPage {
  const factory({
    required String id,
    required int position,
    required PageLook look,
    required int quarterTurns,
  }) = _ScanPage;
}
