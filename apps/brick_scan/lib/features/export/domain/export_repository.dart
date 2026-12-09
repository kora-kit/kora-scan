import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';

typedef ExportProgress = ({int done, int total});

abstract interface class ExportRepository {
  Future<int> newTicket();

  Stream<ExportProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<int, ExportFailure>> exportPdf({
    required int ticket,
    required String documentId,
    required ExportPaper paper,
    required String destination,
  });
}
