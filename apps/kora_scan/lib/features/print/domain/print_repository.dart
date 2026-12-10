import 'dart:typed_data';

import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/export/domain/export_paper.dart';
import 'package:kora_scan/features/print/domain/print_failure.dart';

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
