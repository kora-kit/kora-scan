import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/domain/sign_placement.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';

typedef SignProgress = ({int done, int total});

abstract interface class SignRepository {
  Future<Result<List<SavedSignature>, SignFailure>> list();

  Future<Result<SavedSignature, SignFailure>> save(
    List<InkStroke> strokes, {
    InkStyle style,
  });

  Future<Result<DrawnSignature, SignFailure>> preview(
    List<InkStroke> strokes, {
    InkStyle style,
  });

  Future<Result<LiftedSignature, SignFailure>> lift(PhotoLift lift);

  Future<Result<SavedSignature, SignFailure>> importPhoto(PhotoLift lift);

  Future<Result<TextStamp, SignFailure>> stamp(String text);

  Future<Result<void, SignFailure>> delete(String id);

  Future<Result<Uint8List, SignFailure>> ink(String id);

  Future<Result<SignPage, SignFailure>> page(String pageId);

  Future<int> newTicket();

  Stream<SignProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<ScanDocument, SignFailure>> place({
    required int ticket,
    required String documentId,
    required List<SignPlacement> placements,
    required List<InkStroke>? drawing,
    required String title,
    InkStyle style,
  });
}
