import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';
import 'package:brick_scan/features/trash/domain/trash_repository.dart';

class MemoryTrashRepository implements TrashRepository {
  new({List<DeletedScan> deleted = const [], this.folders = const {}})
    : _deleted = [...deleted];

  final List<DeletedScan> _deleted;
  final Set<String> folders;
  final List<String> restored = [];

  void hold(DeletedScan deleted) => _deleted.insert(0, deleted);

  bool holds(String id) => _deleted.any((d) => d.document.id == id);

  @override
  Future<Result<List<DeletedScan>, TrashFailure>> list() async =>
      Ok(List.unmodifiable(_deleted));

  @override
  Future<Result<RestoredScan, TrashFailure>> restore(String id) async {
    final index = _deleted.indexWhere((d) => d.document.id == id);
    if (index < 0) return const Err(TrashNotFound());
    final document = _deleted.removeAt(index).document;
    restored.add(id);
    final folder = document.folderId;
    final missing = folder != null && !folders.contains(folder);
    return Ok((
      document: missing ? document.copyWith(folderId: null) : document,
      folderMissing: missing,
    ));
  }

  @override
  Future<Result<int, TrashFailure>> remove(String id) async {
    final before = _deleted.length;
    _deleted.removeWhere((d) => d.document.id == id);
    if (_deleted.length == before) return const Err(TrashNotFound());
    return const Ok(1);
  }

  @override
  Future<Result<int, TrashFailure>> empty() async {
    final count = _deleted.length;
    _deleted.clear();
    return Ok(count);
  }
}
