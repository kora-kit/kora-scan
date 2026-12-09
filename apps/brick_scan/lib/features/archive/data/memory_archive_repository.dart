import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/archive/domain/archive_failure.dart';
import 'package:brick_scan/features/archive/domain/archive_repository.dart';

class MemoryArchiveRepository implements ArchiveRepository {
  new({this.contents, this.failure});

  ArchiveContents? contents;
  ArchiveFailure? failure;
  final exported = <({ArchiveScope scope, String destination})>[];
  final imported = <String>[];
  final cancelled = <int>{};
  int _tickets = 0;

  @override
  Future<int> newTicket() async => ++_tickets;

  @override
  Stream<ArchiveProgress> watch(int ticket) => const Stream.empty();

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<ArchiveCounts, ArchiveFailure>> export({
    required int ticket,
    required ArchiveScope scope,
    required String destination,
  }) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    exported.add((scope: scope, destination: destination));
    return const Ok((folders: 1, documents: 2, pages: 3, signatures: 0));
  }

  @override
  Future<Result<ArchiveContents, ArchiveFailure>> inspect(String path) async {
    final known = contents;
    if (known == null) return const Err(ArchiveNotRecognised());
    return Ok(known);
  }

  @override
  Future<Result<ArchiveImportReport, ArchiveFailure>> import({
    required int ticket,
    required String path,
  }) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    final counts = contents?.counts;
    if (counts == null) return const Err(ArchiveNotRecognised());
    imported.add(path);
    return Ok((
      foldersCreated: counts.folders,
      documents: counts.documents,
      pages: counts.pages,
      signatures: counts.signatures,
      refused: 0,
      cancelled: false,
    ));
  }
}
