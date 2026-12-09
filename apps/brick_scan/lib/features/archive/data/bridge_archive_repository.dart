import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/archive/domain/archive_failure.dart';
import 'package:brick_scan/features/archive/domain/archive_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);

class BridgeArchiveRepository implements ArchiveRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<ArchiveProgress> watch(int ticket) async* {
    final engine = await _engine();
    await for (final _ in Stream<void>.periodic(_pollEvery)) {
      final step = engine.ticketProgress(ticket: BigInt.from(ticket));
      if (step == null) return;
      yield (done: step.done.toInt(), total: step.total.toInt());
    }
  }

  @override
  Future<void> cancel(int ticket) async {
    (await _engine()).cancelTicket(ticket: BigInt.from(ticket));
  }

  @override
  Future<Result<ArchiveCounts, ArchiveFailure>> export({
    required int ticket,
    required ArchiveScope scope,
    required String destination,
  }) => _guard(() async {
    final summary = await (await _engine()).exportArchive(
      ticket: BigInt.from(ticket),
      folderIds: scope.folderIds,
      includeUnfiled: scope.includeUnfiled,
      destination: destination,
    );
    return (
      folders: summary.folders,
      documents: summary.documents,
      pages: summary.pages,
      signatures: summary.signatures,
    );
  });

  @override
  Future<Result<ArchiveContents, ArchiveFailure>> inspect(String path) =>
      _guard(() async {
        final info = await (await _engine()).inspectArchive(path: path);
        return (
          counts: (
            folders: info.folders,
            documents: info.documents,
            pages: info.pages,
            signatures: info.signatures,
          ),
          writer: info.writer,
          created: DateTime.fromMillisecondsSinceEpoch(
            info.createdMillis,
            isUtc: true,
          ),
        );
      });

  @override
  Future<Result<ArchiveImportReport, ArchiveFailure>> import({
    required int ticket,
    required String path,
  }) => _guard(() async {
    final report = await (await _engine()).importArchive(
      ticket: BigInt.from(ticket),
      path: path,
    );
    return (
      foldersCreated: report.foldersCreated,
      documents: report.documents,
      pages: report.pages,
      signatures: report.signatures,
      refused: report.refused.length,
      cancelled: report.cancelled,
    );
  });

  Future<Result<T, ArchiveFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'command.cancelled' => const ArchiveCancelled(),
        'scan.data.not_an_archive' => const ArchiveNotRecognised(),
        'scan.data.newer_version' => const ArchiveNewerVersion(),
        'scan.data.damaged' => const ArchiveDamaged(),
        'scan.export.write_failed' => const ArchiveNotWritten(),
        'scan.folder.not_found' => const ArchiveFolderMissing(),
        final code => ArchiveUnexpected(code),
      });
    }
  }
}
