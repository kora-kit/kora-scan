import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/domain/sign_placement.dart';
import 'package:brick_scan/features/sign/domain/sign_repository.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/signing.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);
const _pageSide = 1600;

class BridgeSignRepository implements SignRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<Result<List<SavedSignature>, SignFailure>> list() => _guard(
    () async => [
      for (final saved in await (await _engine()).listSignatures())
        _signature(saved),
    ],
  );

  @override
  Future<Result<SavedSignature, SignFailure>> save(
    List<InkStroke> strokes, {
    InkStyle style = const InkStyle(),
  }) => _guard(() async {
    final saved = await (await _engine()).saveSignatureIn(
      strokes: _points(strokes),
      strokeWidth: style.strokeWidth,
      ink: style.ink.name,
    );
    return _signature(saved);
  });

  @override
  Future<Result<DrawnSignature, SignFailure>> preview(
    List<InkStroke> strokes, {
    InkStyle style = const InkStyle(),
  }) => _guard(() async {
    final drawn = await (await _engine()).previewDrawingIn(
      strokes: _points(strokes),
      strokeWidth: style.strokeWidth,
      ink: style.ink.name,
    );
    return DrawnSignature(
      strokes: strokes,
      ink: drawn.png,
      width: drawn.width,
      height: drawn.height,
      style: style,
    );
  });

  @override
  Future<Result<LiftedSignature, SignFailure>> lift(PhotoLift lift) =>
      _guard(photo: true, () async {
        final lifted = await (await _engine()).liftSignature(
          path: lift.path,
          strength: lift.strength,
          ink: lift.ink.name,
          region: _region(lift.region),
        );
        return LiftedSignature(
          ink: lifted.png,
          width: lifted.width,
          height: lifted.height,
          region: InkRegion(
            left: lifted.region.left,
            top: lifted.region.top,
            right: lifted.region.right,
            bottom: lifted.region.bottom,
          ),
        );
      });

  @override
  Future<Result<SavedSignature, SignFailure>> importPhoto(PhotoLift lift) =>
      _guard(photo: true, () async {
        final saved = await (await _engine()).importSignature(
          path: lift.path,
          strength: lift.strength,
          ink: lift.ink.name,
          region: _region(lift.region),
        );
        return _signature(saved);
      });

  static rust.ScanInkRegion? _region(InkRegion? region) => region == null
      ? null
      : rust.ScanInkRegion(
          left: region.left,
          top: region.top,
          right: region.right,
          bottom: region.bottom,
        );

  @override
  Future<Result<TextStamp, SignFailure>> stamp(String text) => _guard(() async {
    final drawn = await (await _engine()).previewStamp(text: text);
    return TextStamp(
      text: text,
      ink: drawn.png,
      width: drawn.width,
      height: drawn.height,
    );
  });

  static List<List<rust.ScanInkPoint>> _points(List<InkStroke> strokes) => [
    for (final stroke in strokes)
      [
        for (final sample in stroke)
          rust.ScanInkPoint(
            x: sample.x,
            y: sample.y,
            pressure: sample.pressure,
          ),
      ],
  ];

  @override
  Future<Result<void, SignFailure>> delete(String id) =>
      _guard(() async => await (await _engine()).deleteSignature(id: id));

  @override
  Future<Result<Uint8List, SignFailure>> ink(String id) => _guard(
    () async =>
        Uint8List.fromList(await (await _engine()).renderSignature(id: id)),
  );

  @override
  Future<Result<SignPage, SignFailure>> page(String pageId) => _guard(() async {
    final bytes = Uint8List.fromList(
      await (await _engine()).renderPage(pageId: pageId, maxSide: _pageSide),
    );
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
  });

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<SignProgress> watch(int ticket) async* {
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
  Future<Result<ScanDocument, SignFailure>> place({
    required int ticket,
    required String documentId,
    required List<SignPlacement> placements,
    required List<InkStroke>? drawing,
    required String title,
    InkStyle style = const InkStyle(),
  }) => _guard(() async {
    final signed = await (await _engine()).placeSignaturesIn(
      ticket: BigInt.from(ticket),
      documentId: documentId,
      placements: [
        for (final placement in placements)
          rust.ScanPlacement(
            pageId: placement.pageId,
            signatureId: placement.signatureId,
            text: placement.text,
            left: placement.left,
            top: placement.top,
            width: placement.width,
            turn: placement.turn,
          ),
      ],
      drawing: drawing == null
          ? null
          : rust.ScanDrawing(
              strokes: _points(drawing),
              strokeWidth: style.strokeWidth,
              ink: style.ink.name,
            ),
      title: title,
    );
    return BridgeDocumentRepository.documentFromRust(signed);
  });

  static SavedSignature _signature(rust.ScanSignature saved) => SavedSignature(
    id: saved.id,
    width: saved.width,
    height: saved.height,
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      saved.createdAt * Duration.millisecondsPerSecond,
      isUtc: true,
    ),
  );

  Future<Result<T, SignFailure>> _guard<T>(
    Future<T> Function() call, {
    bool photo = false,
  }) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.signature.no_ink' => const SignNoInk(),
        'scan.image.file_too_large' ||
        'scan.image.too_many_pixels' => const SignPhotoTooLarge(),
        'scan.image.unsupported' => const SignPhotoUnreadable(),
        'scan.image.not_found' ||
        'scan.image.damaged' when photo => const SignPhotoUnreadable(),
        'command.cancelled' => const SignCancelled(),
        'scan.signature.empty' => const SignEmptyDrawing(),
        'scan.signature.not_found' => const SignSignatureMissing(),
        'scan.signature.out_of_bounds' => const SignOutOfBounds(),
        'scan.stamp.text_too_long' => const SignTextTooLong(),
        'scan.stamp.text_unsupported' => const SignTextUnsupported(),
        'scan.document.not_found' ||
        'scan.page.not_found' => const SignDocumentMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.page.invalid_corners' => const SignPageUnreadable(),
        final code => SignUnexpected(code),
      });
    }
  }
}
