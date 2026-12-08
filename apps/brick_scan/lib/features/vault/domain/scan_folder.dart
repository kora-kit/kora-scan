import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_folder.freezed.dart';

@freezed
abstract class ScanFolder with _$ScanFolder {
  const factory({
    required String id,
    required String name,
    required DateTime createdAt,
  }) = _ScanFolder;
}
