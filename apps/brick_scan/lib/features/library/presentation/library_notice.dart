import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/library/domain/library_repository.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_notice.g.dart';

sealed class LibraryNotice {
  const new();
}

final class NoticeMoved extends LibraryNotice {
  const new(this.moved, this.folderName);

  final List<MovedDocument> moved;
  final String folderName;
}

final class NoticeDeleted extends LibraryNotice {
  const new(this.ids);

  final List<String> ids;
}

final class NoticePinned extends LibraryNotice {
  const new(this.previous, {required this.pinned});

  final List<PinState> previous;
  final bool pinned;
}

final class NoticeUndone extends LibraryNotice {
  const new();
}

final class NoticeFolderCreated extends LibraryNotice {
  const new(this.name);

  final String name;
}

final class NoticeFolderRenamed extends LibraryNotice {
  const new(this.name);

  final String name;
}

final class NoticeFolderDeleted extends LibraryNotice {
  const new(this.name);

  final String name;
}

final class NoticeFolderMoved extends LibraryNotice {
  const new({
    required this.folderId,
    required this.previousParentId,
    required this.name,
    required this.parentName,
  });

  final String folderId;
  final String? previousParentId;
  final String name;
  final String parentName;
}

final class NoticeFolderFailed extends LibraryNotice {
  const new(this.failure);

  final VaultFailure failure;
}

final class NoticeFailed extends LibraryNotice {
  const new(this.failure);

  final LibraryFailure failure;
}

@Riverpod(keepAlive: true)
class LibraryNoticeBoard extends _$LibraryNoticeBoard {
  @override
  LibraryNotice? build() => null;

  LibraryNotice? get notice => state;

  set notice(LibraryNotice? notice) => state = notice;

  void clear() => state = null;
}
