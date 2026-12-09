import 'dart:async';

import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'folder_documents_controller.g.dart';

@riverpod
class FolderDocumentsController extends _$FolderDocumentsController {
  @override
  Future<Result<List<ScanDocument>, DocumentFailure>> build(String? folderId) {
    return ref.watch(documentRepositoryProvider).listDocuments(folderId);
  }

  Future<DocumentFailure?> importImages(TitleFor titleFor) async =>
      switch (await importPictures(titleFor)) {
        Ok() => null,
        Err(:final failure) => failure,
      };

  Future<Result<ScanDocument?, DocumentFailure>> importPictures(
    TitleFor titleFor,
  ) async {
    final source = ref.read(pageImageSourceProvider);
    final picked = await source.pickImages();
    if (picked is! ImagesChosen) return const Ok(null);
    try {
      final result = await ref
          .read(documentRepositoryProvider)
          .createFromImages(
            folderId: folderId,
            title: titleFor(ref.read(clockProvider)(), picked.paths.length),
            imagePaths: picked.paths,
          );
      ref.invalidateSelf();
      await future;
      unawaited(ref.read(textQueueProvider.notifier).resumePending());
      return switch (result) {
        Ok(:final value) => Ok(value),
        Err(:final failure) => Err(failure),
      };
    } finally {
      await source.discardPicked();
    }
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
