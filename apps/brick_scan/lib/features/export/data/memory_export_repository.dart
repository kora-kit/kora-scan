import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_repository.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';

class MemoryExportRepository implements ExportRepository {
  new({this.pageCount = 1, this.failure, this.smallestBytes = 900000});

  final int pageCount;
  final int smallestBytes;
  final ExportFailure? failure;
  final List<
    ({
      String documentId,
      ExportPaper paper,
      String destination,
      int? targetBytes,
      bool protected,
      String? watermark,
      bool markings,
      bool textLayer,
    })
  >
  exports = [];
  final List<
    ({
      String documentId,
      ImageFileFormat format,
      String folder,
      List<String>? pageIds,
    })
  >
  imageExports = [];
  final List<
    ({TextFileKind kind, String destination, String marker, bool withImages})
  >
  textExports = [];
  final Set<int> cancelled = {};
  Completer<void>? gate;
  final _progress = StreamController<ExportProgress>.broadcast();
  int _next = 0;

  void report(int done) => _progress.add((done: done, total: pageCount));

  @override
  Future<int> newTicket() async => ++_next;

  @override
  Stream<ExportProgress> watch(int ticket) => _progress.stream;

  @override
  Future<void> cancel(int ticket) async {
    cancelled.add(ticket);
    final waiting = gate;
    if (waiting != null && !waiting.isCompleted) waiting.complete();
  }

  @override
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
  }) async {
    await gate?.future;
    if (cancelled.contains(ticket)) return const Err(ExportCancelled());
    final refused = failure;
    if (refused != null) return Err(refused);
    exports.add((
      documentId: documentId,
      paper: paper,
      destination: destination,
      targetBytes: targetBytes,
      protected: password != null,
      watermark: watermark,
      markings: markings,
      textLayer: textLayer,
    ));
    final over = targetBytes != null && targetBytes < smallestBytes;
    return Ok((
      pageCount: pageCount,
      byteSize: targetBytes == null || over ? smallestBytes : targetBytes,
      overTarget: over,
    ));
  }

  @override
  Future<Result<List<String>, ExportFailure>> exportImages({
    required int ticket,
    required String documentId,
    required ImageFileFormat format,
    required String folder,
    required String baseName,
    List<String>? pageIds,
  }) async {
    await gate?.future;
    if (cancelled.contains(ticket)) return const Err(ExportCancelled());
    final refused = failure;
    if (refused != null) return Err(refused);
    imageExports.add((
      documentId: documentId,
      format: format,
      folder: folder,
      pageIds: pageIds,
    ));
    final count = pageIds?.length ?? pageCount;
    return Ok([
      for (var page = 1; page <= count; page++)
        '$folder/$baseName $page.${format.code}',
    ]);
  }

  @override
  Future<Result<MadeText, ExportFailure>> exportText({
    required int ticket,
    required String documentId,
    required TextFileKind kind,
    required String destination,
    required String pageMarker,
    required bool withImages,
  }) async {
    await gate?.future;
    if (cancelled.contains(ticket)) return const Err(ExportCancelled());
    final refused = failure;
    if (refused != null) return Err(refused);
    textExports.add((
      kind: kind,
      destination: destination,
      marker: pageMarker,
      withImages: withImages,
    ));
    return Ok((pageCount: pageCount, unreadPages: 0));
  }
}
