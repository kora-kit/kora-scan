import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/trash/data/trash_providers.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'trash_controller.g.dart';

sealed class TrashNotice {
  const new();
}

final class TrashRestoredUnfiled extends TrashNotice {
  const new(this.title);

  final String title;
}

final class TrashRestoredMany extends TrashNotice {
  const new({required this.count, required this.toNoFolder});

  final int count;
  final bool toNoFolder;
}

final class TrashManyFailed extends TrashNotice {
  const new(this.failure);

  final LibraryFailure failure;
}

final class TrashActionFailed extends TrashNotice {
  const new(this.failure);

  final TrashFailure failure;
}

@riverpod
class TrashController extends _$TrashController {
  @override
  Future<Result<List<DeletedScan>, TrashFailure>> build() =>
      ref.watch(trashRepositoryProvider).list();

  Future<TrashNotice?> restore(String id) async {
    final result = await ref.read(trashRepositoryProvider).restore(id);
    await _refresh();
    return switch (result) {
      Ok(value: (:final document, folderMissing: true)) => TrashRestoredUnfiled(
        document.title,
      ),
      Ok() => null,
      Err(:final failure) => TrashActionFailed(failure),
    };
  }

  Future<TrashNotice> restoreMany(List<String> ids) async {
    final result = await ref
        .read(libraryRepositoryProvider)
        .restoreDocuments(ids);
    await _refresh();
    return switch (result) {
      Ok(:final value) => TrashRestoredMany(
        count: value.length,
        toNoFolder: value.any((restored) => restored.folderMissing),
      ),
      Err(:final failure) => TrashManyFailed(failure),
    };
  }

  Future<TrashNotice?> remove(String id) async =>
      await _settle(await ref.read(trashRepositoryProvider).remove(id));

  Future<TrashNotice?> empty() async =>
      await _settle(await ref.read(trashRepositoryProvider).empty());

  Future<TrashNotice?> _settle(Result<int, TrashFailure> result) async {
    await _refresh();
    return switch (result) {
      Ok() => null,
      Err(:final failure) => TrashActionFailed(failure),
    };
  }

  Future<void> _refresh() async {
    ref
      ..invalidateSelf()
      ..invalidate(folderDocumentsControllerProvider);
    await future;
  }
}
