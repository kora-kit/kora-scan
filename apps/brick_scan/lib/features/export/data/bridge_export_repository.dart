import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_repository.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);

class BridgeExportRepository implements ExportRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<ExportProgress> watch(int ticket) async* {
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
  }) {
    return _guard(() async {
      final file = await (await _engine()).exportPdf(
        ticket: BigInt.from(ticket),
        documentId: documentId,
        destination: destination,
        options: rust.ScanPdfOptions(
          paper: paper.code,
          targetBytes: targetBytes == null ? null : BigInt.from(targetBytes),
          password: password,
          watermark: watermark,
          textLayer: textLayer,
          markings: markings,
        ),
      );
      return (
        pageCount: file.pageCount,
        byteSize: file.byteSize.toInt(),
        overTarget: file.overTarget,
      );
    });
  }

  @override
  Future<Result<List<String>, ExportFailure>> exportImages({
    required int ticket,
    required String documentId,
    required ImageFileFormat format,
    required String folder,
    required String baseName,
    List<String>? pageIds,
  }) {
    return _guard(
      () async => await (await _engine()).exportImages(
        ticket: BigInt.from(ticket),
        documentId: documentId,
        format: format.code,
        folder: folder,
        baseName: baseName,
        pageIds: pageIds,
      ),
    );
  }

  @override
  Future<Result<MadeText, ExportFailure>> exportText({
    required int ticket,
    required String documentId,
    required TextFileKind kind,
    required String destination,
    required String pageMarker,
    required bool withImages,
  }) {
    return _guard(() async {
      final engine = await _engine();
      final file = switch (kind) {
        TextFileKind.plain => await engine.exportPlainText(
          ticket: BigInt.from(ticket),
          documentId: documentId,
          destination: destination,
          pageMarker: pageMarker,
        ),
        TextFileKind.word => await engine.exportWord(
          ticket: BigInt.from(ticket),
          documentId: documentId,
          destination: destination,
          withImages: withImages,
        ),
      };
      return (pageCount: file.pageCount, unreadPages: file.unreadPages);
    });
  }

  Future<Result<T, ExportFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'command.cancelled' => const ExportCancelled(),
        'scan.job.busy' => const ExportBusy(),
        'scan.export.target_too_small' => const ExportTargetTooSmall(),
        'scan.export.bad_password' => const ExportBadPassword(),
        'scan.export.watermark_text' => const ExportWatermarkText(),
        'scan.document.not_found' => const ExportDocumentMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.page.invalid_corners' => const ExportPageUnreadable(),
        'scan.export.write_failed' => const ExportNotWritten(),
        final code => ExportUnexpected(code),
      });
    }
  }
}
