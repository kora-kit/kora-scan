import 'dart:async';
import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/domain/sign_placement.dart';
import 'package:brick_scan/features/sign/domain/sign_repository.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';

class MemorySignRepository implements SignRepository {
  new({this.failure, this.gate});

  SignFailure? failure;
  SignFailure? stampFailure;
  Completer<void>? gate;
  final signatures = <SavedSignature>[];
  final saved = <List<InkStroke>>[];
  final styles = <InkStyle>[];
  final lifts = <PhotoLift>[];
  final imported = <PhotoLift>[];
  SignFailure? Function(PhotoLift lift)? liftFailure;
  Future<void> Function(PhotoLift lift)? liftWait;
  final placed =
      <
        ({
          String documentId,
          List<SignPlacement> placements,
          List<InkStroke>? drawing,
          InkStyle style,
        })
      >[];
  final cancelled = <int>{};
  int _ids = 0;

  @override
  Future<Result<List<SavedSignature>, SignFailure>> list() async =>
      Ok(List.of(signatures.reversed));

  @override
  Future<Result<SavedSignature, SignFailure>> save(
    List<InkStroke> strokes, {
    InkStyle style = const InkStyle(),
  }) async {
    if (strokes.every((stroke) => stroke.isEmpty)) {
      return const Err(SignEmptyDrawing());
    }
    final refused = saveFailure;
    if (refused != null) return Err(refused);
    saved.add(strokes);
    styles.add(style);
    return Ok(_keep());
  }

  SignFailure? saveFailure;

  SavedSignature _keep() {
    final signature = SavedSignature(
      id: 'sig${++_ids}',
      width: 300,
      height: 100,
      createdAt: DateTime.utc(2026),
    );
    signatures.add(signature);
    return signature;
  }

  @override
  Future<Result<LiftedSignature, SignFailure>> lift(PhotoLift lift) async {
    lifts.add(lift);
    await liftWait?.call(lift);
    final refused = liftFailure?.call(lift);
    if (refused != null) return Err(refused);
    return Ok(
      LiftedSignature(
        ink: MemoryDocumentRepository.blankPage,
        width: 300,
        height: 100,
        region:
            lift.region ??
            const InkRegion(left: 0.2, top: 0.3, right: 0.8, bottom: 0.6),
      ),
    );
  }

  @override
  Future<Result<SavedSignature, SignFailure>> importPhoto(
    PhotoLift lift,
  ) async {
    final refused = liftFailure?.call(lift);
    if (refused != null) return Err(refused);
    imported.add(lift);
    return Ok(_keep());
  }

  @override
  Future<Result<DrawnSignature, SignFailure>> preview(
    List<InkStroke> strokes, {
    InkStyle style = const InkStyle(),
  }) async {
    if (strokes.every((stroke) => stroke.isEmpty)) {
      return const Err(SignEmptyDrawing());
    }
    return Ok(
      DrawnSignature(
        strokes: strokes,
        ink: MemoryDocumentRepository.blankPage,
        width: 300,
        height: 100,
        style: style,
      ),
    );
  }

  @override
  Future<Result<TextStamp, SignFailure>> stamp(String text) async {
    final refused = stampFailure;
    if (refused != null) return Err(refused);
    return Ok(
      TextStamp(
        text: text,
        ink: MemoryDocumentRepository.blankPage,
        width: 300,
        height: 60,
      ),
    );
  }

  @override
  Future<Result<void, SignFailure>> delete(String id) async {
    final before = signatures.length;
    signatures.removeWhere((s) => s.id == id);
    return before == signatures.length
        ? const Err(SignSignatureMissing())
        : const Ok(null);
  }

  @override
  Future<Result<Uint8List, SignFailure>> ink(String id) async =>
      Ok(MemoryDocumentRepository.blankPage);

  @override
  Future<Result<SignPage, SignFailure>> page(String pageId) async => Ok(
    SignPage(
      bytes: MemoryDocumentRepository.blankPage,
      width: MemoryDocumentRepository.pageWidth,
      height: MemoryDocumentRepository.pageHeight,
    ),
  );

  @override
  Future<int> newTicket() async => ++_ids;

  @override
  Stream<SignProgress> watch(int ticket) => const Stream.empty();

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<ScanDocument, SignFailure>> place({
    required int ticket,
    required String documentId,
    required List<SignPlacement> placements,
    required List<InkStroke>? drawing,
    required String title,
    InkStyle style = const InkStyle(),
  }) async {
    await gate?.future;
    if (cancelled.contains(ticket)) return const Err(SignCancelled());
    final refused = failure;
    if (refused != null) return Err(refused);
    placed.add((
      documentId: documentId,
      placements: placements,
      drawing: drawing,
      style: style,
    ));
    return Ok(
      ScanDocument(
        id: 'signed',
        folderId: null,
        title: title,
        pageCount: 1,
        changedAt: DateTime.utc(2026),
      ),
    );
  }
}
