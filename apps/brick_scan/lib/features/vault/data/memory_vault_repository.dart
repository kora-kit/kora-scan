import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/domain/vault_repository.dart';

class MemoryVaultRepository implements VaultRepository {
  new({List<ScanFolder> folders = const [], this.loadFailure})
    : _folders = [...folders];

  static const maxNameLength = 80;

  final List<ScanFolder> _folders;
  VaultFailure? loadFailure;
  int _nextId = 0;

  @override
  Future<Result<List<ScanFolder>, VaultFailure>> listFolders() async {
    final failure = loadFailure;
    if (failure != null) return Err(failure);
    final sorted = [..._folders]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return Ok(sorted);
  }

  @override
  Future<Result<ScanFolder, VaultFailure>> createFolder(String name) async {
    final trimmed = name.trim();
    final taken = _folders.any(
      (folder) => folder.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (trimmed.isEmpty || trimmed.length > maxNameLength || taken) {
      return const Err(VaultInvalidName());
    }
    final folder = ScanFolder(
      id: 'memory-${_nextId++}',
      name: trimmed,
      createdAt: DateTime.utc(2026),
    );
    _folders.add(folder);
    return Ok(folder);
  }
}
