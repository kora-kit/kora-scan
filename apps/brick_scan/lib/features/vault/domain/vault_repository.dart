import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';

abstract interface class VaultRepository {
  Future<Result<List<ScanFolder>, VaultFailure>> listFolders();

  Future<Result<ScanFolder, VaultFailure>> createFolder(String name);
}
