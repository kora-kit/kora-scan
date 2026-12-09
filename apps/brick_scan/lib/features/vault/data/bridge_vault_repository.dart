import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/domain/vault_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgeVaultRepository implements VaultRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<Result<List<ScanFolder>, VaultFailure>> listFolders() {
    return _guard(() async {
      final folders = await (await _engine()).listFolders();
      return folders.map(_toDomain).toList(growable: false);
    });
  }

  @override
  Future<Result<ScanFolder, VaultFailure>> createFolder(
    String name, {
    String? parentId,
  }) {
    return _guard(() async {
      return _toDomain(
        await (await _engine()).createFolderIn(name: name, parentId: parentId),
      );
    });
  }

  @override
  Future<Result<MovedFolder, VaultFailure>> moveFolder(
    String id,
    String? parentId,
  ) {
    return _guard(() async {
      final moved = await (await _engine()).moveFolder(
        id: id,
        parentId: parentId,
      );
      return (
        folder: _toDomain(moved.folder),
        previousParentId: moved.previousParentId,
      );
    });
  }

  @override
  Future<Result<ScanFolder, VaultFailure>> renameFolder(
    String id,
    String name,
  ) {
    return _guard(() async {
      return _toDomain(
        await (await _engine()).renameFolder(id: id, name: name),
      );
    });
  }

  @override
  Future<Result<void, VaultFailure>> deleteFolder(
    String id,
    FolderDocuments documents,
  ) {
    return _guard(() async {
      await (await _engine()).deleteFolder(
        id: id,
        deleteDocuments: switch (documents) {
          FolderDocuments.delete => true,
          FolderDocuments.moveOut => false,
        },
      );
    });
  }

  Future<Result<T, VaultFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(_toFailure(failure.code));
    }
  }

  static ScanFolder _toDomain(rust.ScanFolder folder) => ScanFolder(
    id: folder.id,
    name: folder.name,
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      folder.createdAt * Duration.millisecondsPerSecond,
      isUtc: true,
    ),
    parentId: folder.parentId,
    depth: folder.depth,
    documentCount: folder.documentCount,
  );

  static VaultFailure _toFailure(String code) => switch (code) {
    'command.invalid_input' => const VaultInvalidName(),
    'scan.folder.not_found' => const VaultFolderNotFound(),
    'scan.folder.name_taken' => const VaultNameTaken(),
    'scan.folder.too_deep' => const VaultTooDeep(),
    'scan.folder.into_itself' => const VaultIntoItself(),
    'storage.wrong_key' || 'storage.invalid_key' => const VaultLocked(),
    'storage.database_newer' => const VaultNewerData(),
    _ => VaultUnexpected(code),
  };
}
