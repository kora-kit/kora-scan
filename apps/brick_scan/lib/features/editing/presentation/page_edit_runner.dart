import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/document_repository.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/flatten/domain/flatten_repository.dart';

final class PageEditRunner {
  const new({
    required this.documentId,
    required this.documents,
    required this.flatten,
  });

  final String documentId;
  final DocumentRepository documents;
  final FlattenRepository flatten;

  Future<DocumentFailure?> run(PageEdit edit) async {
    switch (edit) {
      case LookEdit(:final after):
        for (final MapEntry(:key, :value) in after.entries) {
          final failure = _failure(await documents.setLook(key, value));
          if (failure != null) return failure;
        }
        return null;
      case SizeEdit(:final after):
        for (final MapEntry(:key, :value) in after.entries) {
          final failure = _failure(await documents.setPageSize(key, value));
          if (failure != null) return failure;
        }
        return null;
      case RotateEdit(:final pageIds, :final quarterTurns):
        if (quarterTurns % 4 == 0) return null;
        if (pageIds.length == 1) {
          return _failure(
            await documents.rotatePage(
              pageIds.single,
              quarterTurns: quarterTurns,
            ),
          );
        }
        return _failure(
          await documents.rotatePages(
            documentId,
            pageIds,
            quarterTurns: quarterTurns,
          ),
        );
      case CornersEdit(:final pageId, :final after, :final back):
        return _failure(
          back
              ? await documents.setBackCorners(pageId, after)
              : await documents.setCorners(pageId, after),
        );
      case OrderEdit(:final after):
        return _failure(await documents.reorderPages(documentId, after));
      case FlattenEdit(:final pageId, :final on):
        return switch (await flatten.setPage(pageId, on: on)) {
          Ok() => null,
          Err() => const DocumentUnexpected('scan.retouch.flatten'),
        };
      case AdjustEdit(:final after, :final documentId?)
          when after.values.toSet().length == 1:
        final value = after.values.first;
        return _failure(
          await documents.setDocumentAdjustments(
            documentId,
            brightness: value.brightness,
            contrast: value.contrast,
          ),
        );
      case AdjustEdit(:final after):
        for (final MapEntry(:key, :value) in after.entries) {
          final failure = _failure(
            await documents.setAdjustments(
              key,
              brightness: value.brightness,
              contrast: value.contrast,
            ),
          );
          if (failure != null) return failure;
        }
        return null;
      case TrimEdit(:final pageId, :final after):
        return _failure(await documents.setTrim(pageId, after));
      case CombinedEdit(:final edits):
        for (final part in edits) {
          final failure = await run(part);
          if (failure != null) return failure;
        }
        return null;
    }
  }

  DocumentFailure? _failure<T>(Result<T, DocumentFailure> result) =>
      switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      };
}
