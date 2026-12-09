import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'page_preview.g.dart';

const _previewSide = 1024;

@riverpod
Future<Result<Uint8List, DocumentFailure>> pagePreview(Ref ref, ScanPage page) {
  return ref.read(documentRepositoryProvider).renderPage(page.id, _previewSide);
}

@riverpod
Future<Result<Uint8List, DocumentFailure>> pageWithoutLook(
  Ref ref,
  ScanPage page,
) async {
  final preview = await ref
      .read(documentRepositoryProvider)
      .previewLook(page.id, look: PageLook.original, maxSide: _previewSide);
  return switch (preview) {
    Ok(:final value) => Ok(value.image),
    Err(:final failure) => Err(failure),
  };
}
