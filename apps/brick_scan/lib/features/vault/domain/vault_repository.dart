import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';

typedef MovedFolder = ({ScanFolder folder, String? previousParentId});

abstract interface class VaultRepository {
  Future<Result<List<ScanFolder>, VaultFailure>> listFolders();

  Future<Result<ScanFolder, VaultFailure>> createFolder(
    String name, {
    String? parentId,
  });

  Future<Result<ScanFolder, VaultFailure>> renameFolder(String id, String name);

  Future<Result<MovedFolder, VaultFailure>> moveFolder(
    String id,
    String? parentId,
  );

  Future<Result<void, VaultFailure>> deleteFolder(
    String id,
    FolderDocuments documents,
  );
}
