import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgeLongPictureRepository implements LongPictureRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Future<void> cancel(int ticket) async {
    (await _engine()).cancelTicket(ticket: BigInt.from(ticket));
  }

  @override
  Future<Result<LongPicture, LongPictureFailure>> make({
    required int ticket,
    required String documentId,
    required LongPictureWidth width,
    required bool gap,
    required String folder,
    required String baseName,
    List<String>? pageIds,
  }) async {
    try {
      final made = await (await _engine()).exportLongImage(
        ticket: BigInt.from(ticket),
        documentId: documentId,
        options: rust.ScanLongImageOptions(
          pageIds: pageIds,
          gap: gap,
          width: width.pixels,
        ),
        folder: folder,
        baseName: baseName,
      );
      return Ok((
        path: made.path,
        width: made.width,
        height: made.height,
        pageCount: made.pageCount,
      ));
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'command.cancelled' => const LongPictureCancelled(),
        'scan.export.too_tall' => const LongPictureTooTall(),
        'scan.job.busy' => const LongPictureBusy(),
        'scan.document.not_found' => const LongPictureDocumentMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.page.not_found' ||
        'scan.page.invalid_corners' => const LongPicturePageUnreadable(),
        'scan.export.write_failed' => const LongPictureNotWritten(),
        final code => LongPictureUnexpected(code),
      });
    }
  }
}
