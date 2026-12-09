import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/library/domain/library_repository.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_notice.dart';
import 'package:brick_scan/features/trash/presentation/trash_controller.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_actions.g.dart';

@Riverpod(keepAlive: true)
class LibraryActions extends _$LibraryActions {
  @override
  void build() {}

  LibraryRepository get _repository => ref.read(libraryRepositoryProvider);

  LibraryNoticeBoard get _board =>
      ref.read(libraryNoticeBoardProvider.notifier);

  Future<bool> move(
    List<ScanDocument> documents, {
    required String? folderId,
    required String folderName,
  }) async {
    final result = await _repository.moveDocuments([
      for (final document in documents) document.id,
    ], folderId);
    return await _settle(result, (moved) => NoticeMoved(moved, folderName));
  }

  Future<bool> delete(List<ScanDocument> documents) async {
    final ids = [for (final document in documents) document.id];
    final result = await _repository.deleteDocuments(ids);
    return await _settle(result, (_) => NoticeDeleted(ids));
  }

  Future<bool> pin(List<ScanDocument> documents, {required bool pinned}) async {
    final result = await _repository.pinDocuments([
      for (final document in documents) document.id,
    ], pinned: pinned);
    return await _settle(
      result,
      (previous) => NoticePinned(previous, pinned: pinned),
    );
  }

  Future<bool> moveFolder(
    ScanFolder folder, {
    required String? parentId,
    required String parentName,
  }) async {
    final result = await ref
        .read(vaultControllerProvider.notifier)
        .moveFolder(folder.id, parentId);
    _refresh();
    switch (result) {
      case Ok(:final value):
        _board.notice = NoticeFolderMoved(
          folderId: folder.id,
          previousParentId: value.previousParentId,
          name: folder.name,
          parentName: parentName,
        );
        return true;
      case Err(:final failure):
        _board.notice = NoticeFolderFailed(failure);
        return false;
    }
  }

  Future<void> undo(LibraryNotice notice) async {
    switch (notice) {
      case NoticeFolderMoved(:final folderId, :final previousParentId):
        final result = await ref
            .read(vaultControllerProvider.notifier)
            .moveFolder(folderId, previousParentId);
        _refresh();
        _board.notice = switch (result) {
          Ok() => const NoticeUndone(),
          Err(:final failure) => NoticeFolderFailed(failure),
        };
      case NoticeMoved(:final moved):
        final byFolder = <String?, List<String>>{};
        for (final entry in moved) {
          byFolder.putIfAbsent(entry.previousFolderId, () => []).add(entry.id);
        }
        for (final MapEntry(key: folder, value: ids) in byFolder.entries) {
          final result = await _repository.moveDocuments(ids, folder);
          if (result case Err(:final failure)) return _fail(failure);
        }
        _undone();
      case NoticePinned(:final previous):
        final result = await _repository.restorePins(previous);
        if (result case Err(:final failure)) return _fail(failure);
        _undone();
      case NoticeDeleted(:final ids):
        final result = await _repository.restoreDocuments(ids);
        if (result case Err(:final failure)) return _fail(failure);
        _undone();
      default:
        _board.clear();
    }
  }

  Future<bool> _settle<T>(
    Result<T, LibraryFailure> result,
    LibraryNotice Function(T value) notice,
  ) async {
    _refresh();
    switch (result) {
      case Ok(:final value):
        ref.read(librarySelectionProvider.notifier).end();
        _board.notice = notice(value);
        return true;
      case Err(:final failure):
        _board.notice = NoticeFailed(failure);
        return false;
    }
  }

  void _undone() {
    _refresh();
    _board.notice = const NoticeUndone();
  }

  void _fail(LibraryFailure failure) {
    _refresh();
    _board.notice = NoticeFailed(failure);
  }

  void _refresh() {
    ref
      ..invalidate(folderDocumentsControllerProvider)
      ..invalidate(trashControllerProvider);
  }
}
