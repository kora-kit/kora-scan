import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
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
    if (!_isAvailable(trimmed, exceptId: null)) {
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

  @override
  Future<Result<ScanFolder, VaultFailure>> renameFolder(
    String id,
    String name,
  ) async {
    final index = _folders.indexWhere((folder) => folder.id == id);
    if (index < 0) return const Err(VaultFolderNotFound());
    final trimmed = name.trim();
    if (!_isAvailable(trimmed, exceptId: id)) {
      return const Err(VaultInvalidName());
    }
    final renamed = _folders[index].copyWith(name: trimmed);
    _folders[index] = renamed;
    return Ok(renamed);
  }

  @override
  Future<Result<void, VaultFailure>> deleteFolder(
    String id,
    FolderDocuments documents,
  ) async {
    final index = _folders.indexWhere((folder) => folder.id == id);
    if (index < 0) return const Err(VaultFolderNotFound());
    _folders.removeAt(index);
    return const Ok(null);
  }

  bool _isAvailable(String name, {required String? exceptId}) {
    if (name.isEmpty || name.length > maxNameLength) return false;
    return !_folders.any(
      (folder) =>
          folder.id != exceptId &&
          folder.name.toLowerCase() == name.toLowerCase(),
    );
  }
}
