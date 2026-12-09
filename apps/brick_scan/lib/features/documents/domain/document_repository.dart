import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';

abstract interface class DocumentRepository {
  Future<Result<List<ScanDocument>, DocumentFailure>> listDocuments(
    String? folderId,
  );

  Future<Result<ScanDocument, DocumentFailure>> createFromImages({
    required String? folderId,
    required String title,
    required List<String> imagePaths,
  });

  Future<Result<DocumentDetail, DocumentFailure>> getDocument(String id);

  Future<Result<ScanDocument, DocumentFailure>> renameDocument(
    String id,
    String title,
  );

  Future<Result<void, DocumentFailure>> deleteDocument(String id);

  Future<Result<ScanPage, DocumentFailure>> setLook(
    String pageId,
    PageLook look,
  );

  Future<Result<ScanPage, DocumentFailure>> setPageSize(
    String pageId,
    PageSize? size,
  );

  Future<Result<List<ScanPage>, DocumentFailure>> splitFacingPages(
    String pageId, {
    required double splitAt,
    required bool rightFirst,
  });

  Future<Result<List<PageCode>, DocumentFailure>> readCodes(String pageId);

  Future<Result<ScanPage, DocumentFailure>> rotatePage(
    String pageId, {
    int quarterTurns = 1,
  });

  Future<Result<List<ScanPage>, DocumentFailure>> rotatePages(
    String documentId,
    List<String> pageIds, {
    required int quarterTurns,
  });

  Future<Result<List<ScanPage>, DocumentFailure>> reorderPages(
    String documentId,
    List<String> pageIds,
  );

  Future<Result<List<ScanPage>, DocumentFailure>> deletePage(
    String documentId,
    String pageId,
  );

  Future<Result<Uint8List, DocumentFailure>> renderPage(
    String pageId,
    int maxSide,
  );

  Future<Result<Uint8List, DocumentFailure>> renderOriginal(
    String pageId,
    int maxSide,
  );

  Future<Result<PageCorners?, DocumentFailure>> detectEdges(String pageId);

  Future<Result<Uint8List, DocumentFailure>> renderBackOriginal(
    String pageId,
    int maxSide,
  );

  Future<Result<PageCorners?, DocumentFailure>> detectBackEdges(String pageId);

  Future<Result<ScanPage, DocumentFailure>> setBackCorners(
    String pageId,
    PageCorners? corners,
  );

  Future<Result<ScanPage, DocumentFailure>> setCorners(
    String pageId,
    PageCorners? corners,
  );

  CornerProblem? cornerProblem(int width, int height, PageCorners corners);
}
