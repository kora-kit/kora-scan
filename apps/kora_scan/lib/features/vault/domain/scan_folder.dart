import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_folder.freezed.dart';

const maxFolderDepth = 8;

@freezed
abstract class ScanFolder with _$ScanFolder {
  const factory({
    required String id,
    required String name,
    required DateTime createdAt,
    String? parentId,
    @Default(1) int depth,
    @Default(0) int documentCount,
  }) = _ScanFolder;
}
