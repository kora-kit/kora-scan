import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_document.freezed.dart';

@freezed
abstract class ScanDocument with _$ScanDocument {
  const factory({
    required String id,
    required String? folderId,
    required String title,
    required int pageCount,
    required DateTime changedAt,
    DateTime? createdAt,
    DateTime? pinnedAt,
    @Default(false) bool titleIsDefault,
  }) = _ScanDocument;
}
