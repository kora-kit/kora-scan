import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/domain/library_entries.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/vault/domain/folder_tree.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_controllers.g.dart';

typedef LibraryDocuments = Result<List<ScanDocument>, DocumentFailure>;

@Riverpod(keepAlive: true)
class LibraryViewController extends _$LibraryViewController {
  @override
  Future<LibraryView> build() =>
      ref.watch(libraryPreferencesProvider).readView();

  LibraryView get _view => state.value ?? const LibraryView();

  Future<void> order(LibraryOrder order) => _write(
    _view.copyWith(order: order, ascending: order == LibraryOrder.title),
  );

  Future<void> reverse() => _write(_view.copyWith(ascending: !_view.ascending));

  Future<void> layout(LibraryLayout layout) =>
      _write(_view.copyWith(layout: layout));

  Future<void> monthHeaders({required bool on}) =>
      _write(_view.copyWith(monthHeaders: on));

  Future<void> _write(LibraryView view) async {
    state = AsyncData(view);
    await ref.read(libraryPreferencesProvider).writeView(view);
  }
}

@riverpod
Future<LibraryDocuments> libraryDocuments(Ref ref, LibraryScope scope) async {
  switch (scope) {
    case NoFolder():
      return await ref.watch(folderDocumentsControllerProvider(null).future);
    case InFolder(:final id):
      return await ref.watch(folderDocumentsControllerProvider(id).future);
    case EveryDocument():
      final folders = await ref.watch(vaultControllerProvider.future);
      final ids = <String?>[
        null,
        if (folders case Ok(:final value)) ...value.map((folder) => folder.id),
      ];
      final lists = await Future.wait([
        for (final id in ids)
          ref.watch(folderDocumentsControllerProvider(id).future),
      ]);
      final documents = <ScanDocument>[];
      for (final list in lists) {
        switch (list) {
          case Ok(:final value):
            documents.addAll(value);
          case Err(:final failure):
            if (failure is! DocumentFolderNotFound) return Err(failure);
        }
      }
      return Ok(documents);
  }
}

@riverpod
Future<Result<List<LibraryEntry>, DocumentFailure>> libraryEntries(
  Ref ref,
  LibraryScope scope,
) async {
  final view = await ref.watch(libraryViewControllerProvider.future);
  final documents = await ref.watch(libraryDocumentsProvider(scope).future);
  return switch (documents) {
    Ok(:final value) => Ok(arrangeDocuments(value, view)),
    Err(:final failure) => Err(failure),
  };
}

@riverpod
FolderTree folderTree(Ref ref) =>
    FolderTree(switch (ref.watch(vaultControllerProvider)) {
      AsyncData(value: Ok(:final value)) => value,
      _ => const <ScanFolder>[],
    });

@riverpod
Map<String?, int> folderCounts(Ref ref) {
  final own = <String?, int>{};
  final documents = ref.watch(libraryDocumentsProvider(const EveryDocument()));
  if (documents case AsyncData(value: Ok(:final value))) {
    for (final document in value) {
      own.update(document.folderId, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  return {
    null: own[null] ?? 0,
    ...ref.watch(folderTreeProvider).countsWithin(own),
  };
}

@riverpod
Future<Result<Uint8List, LibraryFailure>> libraryThumbnail(
  Ref ref,
  String documentId,
  DateTime changedAt,
) => ref.read(libraryRepositoryProvider).thumbnail(documentId);

@riverpod
class LibrarySelection extends _$LibrarySelection {
  @override
  Set<String>? build() => null;

  void start([String? id]) => state = {?id};

  void toggle(String id) {
    final current = state ?? <String>{};
    state = current.contains(id)
        ? ({...current}..remove(id))
        : {...current, id};
  }

  void choose(Iterable<String> ids) => state = {...ids};

  void end() => state = null;
}

@Riverpod(keepAlive: true)
class LibraryWelcome extends _$LibraryWelcome {
  @override
  Future<bool> build() => ref.watch(libraryPreferencesProvider).welcomed();

  Future<void> done() async {
    state = const AsyncData(true);
    await ref.read(libraryPreferencesProvider).markWelcomed();
  }
}

@Riverpod(keepAlive: true)
class ReadAutomatically extends _$ReadAutomatically {
  @override
  Future<bool> build() =>
      ref.watch(libraryPreferencesProvider).readsAutomatically();

  Future<void> set({required bool on}) async {
    state = AsyncData(on);
    await ref.read(libraryPreferencesProvider).setReadsAutomatically(on: on);
  }
}

@Riverpod(keepAlive: true)
class LibraryScopeChoice extends _$LibraryScopeChoice {
  @override
  LibraryScope build() => const EveryDocument();

  LibraryScope get scope => state;

  set scope(LibraryScope scope) => state = scope;
}
