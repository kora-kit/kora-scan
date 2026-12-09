import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/features/flatten/domain/flatten_repository.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pageSide = 1600;
const _pollEvery = Duration(milliseconds: 150);

class BridgeFlattenRepository implements FlattenRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  Future<Result<T, FlattenFailure>> _guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.page.not_found' => const FlattenPageMissing(),
        'scan.document.not_found' => const FlattenDocumentMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.page.invalid_corners' => const FlattenPageUnreadable(),
        'scan.page.imported_pdf' ||
        'scan.page.card_sheet' => const FlattenNotScanned(),
        'scan.retouch.cannot_flatten' => const FlattenNothingToGoBy(),
        final code => FlattenUnexpected(code),
      });
    }
  }

  static Future<SignPage> _page(Uint8List encoded) async {
    final bytes = Uint8List.fromList(encoded);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final page = SignPage(
      bytes: bytes,
      width: descriptor.width,
      height: descriptor.height,
    );
    descriptor.dispose();
    buffer.dispose();
    return page;
  }

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<FlattenProgress> watch(int ticket) async* {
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
  Future<Result<SignPage, FlattenFailure>> current(String pageId) => _guard(
    () async => await _page(
      await (await _engine()).renderPageUnmarked(
        pageId: pageId,
        maxSide: _pageSide,
      ),
    ),
  );

  @override
  Future<Result<SignPage, FlattenFailure>> preview(String pageId) => _guard(
    () async => await _page(
      await (await _engine()).previewFlatten(
        pageId: pageId,
        maxSide: _pageSide,
      ),
    ),
  );

  @override
  Future<Result<void, FlattenFailure>> setPage(
    String pageId, {
    required bool on,
  }) => _guard(() async {
    final engine = await _engine();
    await engine.flattenPage(
      ticket: engine.newTicket(),
      pageId: pageId,
      enabled: on,
    );
  });

  @override
  Future<Result<FlattenReport, FlattenFailure>> setDocument({
    required int ticket,
    required String documentId,
    required bool on,
  }) => _guard(() async {
    final report = await (await _engine()).flattenDocument(
      ticket: BigInt.from(ticket),
      documentId: documentId,
      enabled: on,
    );
    return (
      flattened: report.flattened,
      refused: report.refused,
      cancelled: report.cancelled,
    );
  });
}
