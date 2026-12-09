import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';

typedef PrintProgress = ({int done, int total});

abstract interface class PrintRepository {
  Future<int> newTicket();

  Stream<PrintProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<String, PrintFailure>> prepare({
    required int ticket,
    required String documentId,
    required ExportPaper paper,
  });

  Future<Result<Uint8List, PrintFailure>> take(String fileId);
}
