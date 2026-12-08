import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/domain/vault_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;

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
  Future<Result<ScanFolder, VaultFailure>> createFolder(String name) {
    return _guard(() async {
      return _toDomain(await (await _engine()).createFolder(name: name));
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
  );

  static VaultFailure _toFailure(String code) => switch (code) {
    'command.invalid_input' => const VaultInvalidName(),
    'storage.wrong_key' || 'storage.invalid_key' => const VaultLocked(),
    'storage.database_newer' => const VaultNewerData(),
    _ => VaultUnexpected(code),
  };
}
