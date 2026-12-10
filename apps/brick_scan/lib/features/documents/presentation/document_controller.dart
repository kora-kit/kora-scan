import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_controller.g.dart';

@riverpod
class DocumentNotice extends _$DocumentNotice {
  @override
  DocumentFailure? build(String documentId) => null;

  DocumentFailure? get failure => state;

  set failure(DocumentFailure? failure) => state = failure;
}

@riverpod
class DocumentController extends _$DocumentController {
  @override
  Future<Result<DocumentDetail, DocumentFailure>> build(String documentId) {
    return ref.watch(documentRepositoryProvider).getDocument(documentId);
  }

  Future<DocumentFailure?> rename(String title) => _apply(
    ref.read(documentRepositoryProvider).renameDocument(documentId, title),
    notify: false,
  );

  Future<DocumentFailure?> delete() async {
    final result = await ref
        .read(documentRepositoryProvider)
        .deleteDocument(documentId);
    ref.invalidate(folderDocumentsControllerProvider);
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  Future<void> addPictures() async {
    final source = ref.read(pageImageSourceProvider);
    final picked = await source.pickImages();
    if (picked is! ImagesChosen) return;
    try {
      await _apply(
        ref
            .read(documentRepositoryProvider)
            .addImages(documentId: documentId, imagePaths: picked.paths),
      );
    } finally {
      await source.discardPicked();
    }
  }

  Future<void> setLook(String pageId, PageLook look) =>
      _apply(ref.read(documentRepositoryProvider).setLook(pageId, look));

  Future<void> setPageSize(
    String pageId,
    PageSize? size, {
    bool everyPage = false,
  }) async {
    final repository = ref.read(documentRepositoryProvider);
    final pages = switch (state.value) {
      Ok(:final value) when everyPage => [
        for (final page in value.pages)
          if (!page.fromPdf && page.card == null) page.id,
      ],
      _ => [pageId],
    };
    for (final id in pages) {
      final failure = await _apply(repository.setPageSize(id, size));
      if (failure != null) return;
    }
  }

  Future<DocumentFailure?> splitFacingPages(
    String pageId, {
    required double splitAt,
    required bool rightFirst,
  }) => _apply(
    ref
        .read(documentRepositoryProvider)
        .splitFacingPages(pageId, splitAt: splitAt, rightFirst: rightFirst),
    notify: false,
  );

  Future<void> rotate(String pageId) =>
      _apply(ref.read(documentRepositoryProvider).rotatePage(pageId));

  Future<void> deletePage(String pageId) => _apply(
    ref.read(documentRepositoryProvider).deletePage(documentId, pageId),
  );

  Future<void> movePage(String pageId, int offset) async {
    final current = state.value;
    if (current is! Ok<DocumentDetail, DocumentFailure>) return;
    final order = [for (final page in current.value.pages) page.id];
    final from = order.indexOf(pageId);
    final to = from + offset;
    if (from < 0 || to < 0 || to >= order.length) return;
    order.insert(to, order.removeAt(from));
    await _apply(
      ref.read(documentRepositoryProvider).reorderPages(documentId, order),
    );
  }

  Future<DocumentFailure?> _apply<T>(
    Future<Result<T, DocumentFailure>> call, {
    bool notify = true,
  }) async {
    final result = await call;
    final failure = switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
    if (notify) {
      ref.read(documentNoticeProvider(documentId).notifier).failure = failure;
    }
    ref
      ..invalidateSelf()
      ..invalidate(folderDocumentsControllerProvider);
    await future;
    unawaited(ref.read(textQueueProvider.notifier).resumePending());
    return failure;
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
