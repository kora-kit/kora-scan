import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/features/redact/domain/redact_failure.dart';

typedef RedactProgress = ({int done, int total});

abstract interface class RedactRepository {
  Future<int> newTicket();

  Stream<RedactProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<ScanDocument, RedactFailure>> redact({
    required int ticket,
    required String documentId,
    required List<RedactBox> boxes,
    required String title,
  });
}
