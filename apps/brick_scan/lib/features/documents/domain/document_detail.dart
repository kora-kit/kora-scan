import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_detail.freezed.dart';

@freezed
abstract class DocumentDetail with _$DocumentDetail {
  const factory({
    required ScanDocument document,
    required List<ScanPage> pages,
  }) = _DocumentDetail;
}
