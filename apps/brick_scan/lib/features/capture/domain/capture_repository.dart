import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';

abstract interface class CaptureRepository {
  Future<Result<CapturedPage, CaptureFailure>> store(
    String imagePath, {
    required String? folderId,
    String? replacing,
  });

  Future<Result<List<CapturedPage>, CaptureFailure>> pending();

  Future<Result<Uint8List, CaptureFailure>> preview(String fileId, int maxSide);

  Future<Result<CapturedPage, CaptureFailure>> setCorners(
    String fileId,
    PageCorners? corners,
  );

  Future<Result<PageCorners?, CaptureFailure>> detectEdges(String fileId);

  Future<Result<void, CaptureFailure>> discard(List<String> fileIds);

  Future<Result<void, CaptureFailure>> remove(String fileId);

  Future<Result<void, CaptureFailure>> restore(String fileId);

  Future<Result<void, CaptureFailure>> finaliseRemoved();

  Future<Result<List<PageCode>, CaptureFailure>> readCodes(String fileId);

  Future<Result<Uint8List, CaptureFailure>> previewDocument(
    String documentId,
    int maxSide,
  );

  Future<Result<void, CaptureFailure>> moveToRecentlyDeleted(String documentId);

  Future<Result<List<CapturedPage>, CaptureFailure>> reorder(
    List<String> fileIds,
  );

  Future<Result<PreviewReading, CaptureFailure>> readPreview(
    PreviewFrame frame,
  );

  Future<Result<String, CaptureFailure>> finishCard({
    required String? folderId,
    required String title,
    required PageSize paper,
    required CapturedPage front,
    required CapturedPage? back,
  });

  Future<Result<String, CaptureFailure>> finish({
    required String? folderId,
    required String title,
    required List<CapturedPage> pages,
    PageLook look = PageLook.cleanColour,
    Set<int> facing = const {},
    bool rightFirst = false,
    PageSize? size,
  });

  Future<Result<String, CaptureFailure>> addToDocument({
    required String documentId,
    required List<CapturedPage> pages,
    PageLook look = PageLook.cleanColour,
  });
}
