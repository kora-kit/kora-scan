import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/archive/domain/archive_failure.dart';

const archiveExtension = 'brickscan.zip';
const archiveMimeType = 'application/zip';

typedef ArchiveProgress = ({int done, int total});

typedef ArchiveCounts = ({
  int folders,
  int documents,
  int pages,
  int signatures,
});

typedef ArchiveContents = ({
  ArchiveCounts counts,
  String writer,
  DateTime created,
});

typedef ArchiveImportReport = ({
  int foldersCreated,
  int documents,
  int pages,
  int signatures,
  int refused,
  bool cancelled,
});

typedef ArchiveScope = ({List<String>? folderIds, bool includeUnfiled});

abstract interface class ArchiveRepository {
  Future<int> newTicket();

  Stream<ArchiveProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<ArchiveCounts, ArchiveFailure>> export({
    required int ticket,
    required ArchiveScope scope,
    required String destination,
  });

  Future<Result<ArchiveContents, ArchiveFailure>> inspect(String path);

  Future<Result<ArchiveImportReport, ArchiveFailure>> import({
    required int ticket,
    required String path,
  });
}
