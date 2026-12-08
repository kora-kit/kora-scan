import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'vault_controller.g.dart';

@riverpod
class VaultController extends _$VaultController {
  @override
  Future<Result<List<ScanFolder>, VaultFailure>> build() {
    return ref.watch(vaultRepositoryProvider).listFolders();
  }

  Future<VaultFailure?> createFolder(String name) {
    return _apply(ref.read(vaultRepositoryProvider).createFolder(name));
  }

  Future<VaultFailure?> renameFolder(String id, String name) {
    return _apply(ref.read(vaultRepositoryProvider).renameFolder(id, name));
  }

  Future<VaultFailure?> deleteFolder(String id, FolderDocuments documents) {
    return _apply(
      ref.read(vaultRepositoryProvider).deleteFolder(id, documents),
    );
  }

  Future<VaultFailure?> _apply<T>(Future<Result<T, VaultFailure>> call) async {
    final result = await call;
    final failure = switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
    if (failure == null || failure is VaultFolderNotFound) {
      ref.invalidateSelf();
      await future;
    }
    return failure;
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
