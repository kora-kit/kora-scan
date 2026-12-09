import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';

typedef ExportProgress = ({int done, int total});

typedef MadeText = ({int pageCount, int unreadPages});

typedef MadePdf = ({int pageCount, int byteSize, bool overTarget});

abstract interface class ExportRepository {
  Future<int> newTicket();

  Stream<ExportProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<MadePdf, ExportFailure>> exportPdf({
    required int ticket,
    required String documentId,
    required ExportPaper paper,
    required String destination,
    int? targetBytes,
    String? password,
    String? watermark,
    bool markings = true,
    bool textLayer = true,
  });

  Future<Result<List<String>, ExportFailure>> exportImages({
    required int ticket,
    required String documentId,
    required ImageFileFormat format,
    required String folder,
    required String baseName,
    List<String>? pageIds,
  });

  Future<Result<MadeText, ExportFailure>> exportText({
    required int ticket,
    required String documentId,
    required TextFileKind kind,
    required String destination,
    required String pageMarker,
    required bool withImages,
  });
}
