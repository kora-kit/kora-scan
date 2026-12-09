import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/domain/vault_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'vault_controller.g.dart';

@riverpod
class VaultController extends _$VaultController {
  @override
  Future<Result<List<ScanFolder>, VaultFailure>> build() {
    return ref.watch(vaultRepositoryProvider).listFolders();
  }

  Future<Result<ScanFolder, VaultFailure>> createFolder(
    String name, {
    String? parentId,
  }) {
    return _apply(
      ref.read(vaultRepositoryProvider).createFolder(name, parentId: parentId),
    );
  }

  Future<Result<MovedFolder, VaultFailure>> moveFolder(
    String id,
    String? parentId,
  ) {
    return _apply(ref.read(vaultRepositoryProvider).moveFolder(id, parentId));
  }

  Future<Result<ScanFolder, VaultFailure>> renameFolder(
    String id,
    String name,
  ) {
    return _apply(ref.read(vaultRepositoryProvider).renameFolder(id, name));
  }

  Future<VaultFailure?> deleteFolder(
    String id,
    FolderDocuments documents,
  ) async {
    final result = await _apply(
      ref.read(vaultRepositoryProvider).deleteFolder(id, documents),
    );
    ref.invalidate(folderDocumentsControllerProvider);
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  Future<Result<T, VaultFailure>> _apply<T>(
    Future<Result<T, VaultFailure>> call,
  ) async {
    final result = await call;
    final refresh = switch (result) {
      Ok() || Err(failure: VaultFolderNotFound()) => true,
      Err() => false,
    };
    if (refresh) {
      ref.invalidateSelf();
      await future;
    }
    return result;
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
