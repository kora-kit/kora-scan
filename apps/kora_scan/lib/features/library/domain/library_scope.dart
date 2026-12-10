import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_scope.freezed.dart';

@freezed
sealed class LibraryScope with _$LibraryScope {
  const factory every() = EveryDocument;

  const factory noFolder() = NoFolder;

  const factory folder(String id) = InFolder;

  const new _();

  String? get folderId => switch (this) {
    InFolder(:final id) => id,
    _ => null,
  };
}
