import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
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

  Future<VaultFailure?> createFolder(String name) async {
    final result = await ref.read(vaultRepositoryProvider).createFolder(name);
    switch (result) {
      case Err(:final failure):
        return failure;
      case Ok():
        ref.invalidateSelf();
        await future;
        return null;
    }
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
