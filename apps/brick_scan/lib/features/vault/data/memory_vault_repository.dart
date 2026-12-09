import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/folder_tree.dart';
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

  FolderTree get _tree => FolderTree(_folders);

  @override
  Future<Result<List<ScanFolder>, VaultFailure>> listFolders() async {
    final failure = loadFailure;
    if (failure != null) return Err(failure);
    final tree = _tree;
    final sorted = [
      for (final folder in _folders) folder.copyWith(depth: tree.depth(folder)),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return Ok(sorted);
  }

  @override
  Future<Result<ScanFolder, VaultFailure>> createFolder(
    String name, {
    String? parentId,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > maxNameLength) {
      return const Err(VaultInvalidName());
    }
    final depth = switch (parentId) {
      null => 0,
      final id => switch (_tree.byId(id)) {
        null => null,
        final parent => _tree.depth(parent),
      },
    };
    if (depth == null) return const Err(VaultFolderNotFound());
    if (depth >= maxFolderDepth) return const Err(VaultTooDeep());
    if (_taken(trimmed, parentId, exceptId: null)) {
      return const Err(VaultNameTaken());
    }
    final folder = ScanFolder(
      id: 'memory-${_nextId++}',
      name: trimmed,
      createdAt: DateTime.utc(2026),
      parentId: parentId,
      depth: depth + 1,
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
    if (trimmed.isEmpty || trimmed.length > maxNameLength) {
      return const Err(VaultInvalidName());
    }
    if (_taken(trimmed, _folders[index].parentId, exceptId: id)) {
      return const Err(VaultNameTaken());
    }
    final renamed = _folders[index].copyWith(name: trimmed);
    _folders[index] = renamed;
    return Ok(renamed);
  }

  @override
  Future<Result<MovedFolder, VaultFailure>> moveFolder(
    String id,
    String? parentId,
  ) async {
    final tree = _tree;
    final folder = tree.byId(id);
    if (folder == null) return const Err(VaultFolderNotFound());
    final problem = tree.moveProblem(folder, parentId);
    if (problem != null) return Err(problem);
    if (_taken(folder.name, parentId, exceptId: id)) {
      return const Err(VaultNameTaken());
    }
    final moved = folder.copyWith(parentId: parentId);
    _folders[_folders.indexOf(folder)] = moved;
    return Ok((folder: moved, previousParentId: folder.parentId));
  }

  @override
  Future<Result<void, VaultFailure>> deleteFolder(
    String id,
    FolderDocuments documents,
  ) async {
    final tree = _tree;
    final folder = tree.byId(id);
    if (folder == null) return const Err(VaultFolderNotFound());
    switch (documents) {
      case FolderDocuments.moveOut:
        for (var i = 0; i < _folders.length; i++) {
          if (_folders[i].parentId == id) {
            _folders[i] = _folders[i].copyWith(parentId: folder.parentId);
          }
        }
        _folders.remove(folder);
      case FolderDocuments.delete:
        final doomed = tree.subtree(id).toSet();
        _folders.removeWhere((f) => doomed.contains(f.id));
    }
    return const Ok(null);
  }

  bool _taken(String name, String? parentId, {required String? exceptId}) =>
      _folders.any(
        (folder) =>
            folder.id != exceptId &&
            folder.parentId == parentId &&
            folder.name.toLowerCase() == name.toLowerCase(),
      );
}
