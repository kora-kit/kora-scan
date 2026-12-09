import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';
import 'package:brick_scan/features/trash/domain/trash_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgeTrashRepository implements TrashRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<Result<List<DeletedScan>, TrashFailure>> list() => _guard(() async {
    final listed = await (await _engine()).listDeleted();
    return [
      for (final item in listed)
        (
          document: BridgeDocumentRepository.documentFromRust(item.document),
          daysLeft: item.daysLeft,
        ),
    ];
  });

  @override
  Future<Result<RestoredScan, TrashFailure>> restore(String id) => _guard(
    () async {
      final restored = await (await _engine()).restoreDeleted(id: id);
      return (
        document: BridgeDocumentRepository.documentFromRust(restored.document),
        folderMissing: restored.folderMissing,
      );
    },
  );

  @override
  Future<Result<int, TrashFailure>> remove(String id) =>
      _guard(() async => await (await _engine()).purgeDeleted(id: id));

  @override
  Future<Result<int, TrashFailure>> empty() =>
      _guard(() async => await (await _engine()).purgeDeleted());

  Future<Result<T, TrashFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.document.not_found' => const TrashNotFound(),
        final code => TrashUnexpected(code),
      });
    }
  }
}
