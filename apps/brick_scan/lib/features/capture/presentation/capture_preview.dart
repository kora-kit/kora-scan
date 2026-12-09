import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'capture_preview.g.dart';

const _traySide = 256;
const _pageSide = 1280;

@riverpod
Future<Result<Uint8List, CaptureFailure>> capturePreview(
  Ref ref,
  String fileId,
) => ref.read(captureRepositoryProvider).preview(fileId, _traySide);

@riverpod
Future<Result<Uint8List, CaptureFailure>> madeDocumentPreview(
  Ref ref,
  String documentId,
) => ref.read(captureRepositoryProvider).previewDocument(documentId, _traySide);

@riverpod
Future<Result<Uint8List, CaptureFailure>> capturePagePreview(
  Ref ref,
  String fileId,
) => ref.read(captureRepositoryProvider).preview(fileId, _pageSide);

@riverpod
Future<Result<Uint8List, CaptureFailure>> madeDocumentPagePreview(
  Ref ref,
  String documentId,
) => ref.read(captureRepositoryProvider).previewDocument(documentId, _pageSide);

@riverpod
Future<int> pendingCaptureCount(Ref ref) async =>
    switch (await ref.read(captureRepositoryProvider).pending()) {
      Ok(:final value) => value.length,
      Err() => 0,
    };
