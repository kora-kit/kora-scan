import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';

const _maxWalk = 64;

class FolderTree {
  new(Iterable<ScanFolder> folders)
    : _byId = {for (final folder in folders) folder.id: folder};

  final Map<String, ScanFolder> _byId;

  Iterable<ScanFolder> get all => _byId.values;

  ScanFolder? byId(String? id) => id == null ? null : _byId[id];

  List<ScanFolder> children(String? parentId) => [
    for (final folder in _byId.values)
      if (folder.parentId == parentId) folder,
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  List<ScanFolder> path(ScanFolder folder) {
    final path = <ScanFolder>[];
    ScanFolder? at = folder;
    while (at != null && path.length < _maxWalk) {
      path.insert(0, at);
      at = byId(at.parentId);
    }
    return path;
  }

  int depth(ScanFolder folder) => path(folder).length;

  bool isWithin(String id, String ancestorId) => switch (byId(id)) {
    null => false,
    final folder => path(folder).any((f) => f.id == ancestorId),
  };

  List<String> subtree(String rootId) => [
    for (final folder in _byId.values)
      if (isWithin(folder.id, rootId)) folder.id,
  ];

  int height(String rootId) {
    final root = byId(rootId);
    if (root == null) return 0;
    final base = depth(root);
    var height = 1;
    for (final id in subtree(rootId)) {
      final below = depth(_byId[id]!) - base + 1;
      if (below > height) height = below;
    }
    return height;
  }

  bool canHoldSubfolder(ScanFolder folder) => depth(folder) < maxFolderDepth;

  VaultFailure? moveProblem(ScanFolder folder, String? parentId) {
    if (parentId == null) return null;
    final target = byId(parentId);
    if (target == null) return const VaultFolderNotFound();
    if (isWithin(parentId, folder.id)) return const VaultIntoItself();
    if (depth(target) + height(folder.id) > maxFolderDepth) {
      return const VaultTooDeep();
    }
    return null;
  }

  Map<String, int> countsWithin(Map<String?, int> own) => {
    for (final folder in _byId.values)
      folder.id: subtree(folder.id).fold(0, (sum, id) => sum + (own[id] ?? 0)),
  };
}
