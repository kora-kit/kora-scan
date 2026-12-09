import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/features/redact/domain/redact_failure.dart';
import 'package:brick_scan/features/redact/domain/redact_repository.dart';

class MemoryRedactRepository implements RedactRepository {
  new({this.failure, this.gate});

  RedactFailure? failure;
  Completer<void>? gate;
  final redacted =
      <({String documentId, List<RedactBox> boxes, String title})>[];
  final cancelled = <int>{};
  int _tickets = 0;

  @override
  Future<int> newTicket() async => ++_tickets;

  @override
  Stream<RedactProgress> watch(int ticket) => const Stream.empty();

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<ScanDocument, RedactFailure>> redact({
    required int ticket,
    required String documentId,
    required List<RedactBox> boxes,
    required String title,
  }) async {
    await gate?.future;
    if (cancelled.contains(ticket)) return const Err(RedactCancelled());
    final refused = failure;
    if (refused != null) return Err(refused);
    redacted.add((documentId: documentId, boxes: boxes, title: title));
    return Ok(
      ScanDocument(
        id: 'redacted',
        folderId: null,
        title: title,
        pageCount: 1,
        changedAt: DateTime.utc(2026),
      ),
    );
  }
}
