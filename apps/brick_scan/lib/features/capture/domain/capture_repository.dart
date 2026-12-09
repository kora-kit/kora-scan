import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';

abstract interface class CaptureRepository {
  Future<Result<CapturedPage, CaptureFailure>> store(
    String imagePath, {
    required String? folderId,
    String? replacing,
  });

  Future<Result<List<CapturedPage>, CaptureFailure>> pending();

  Future<Result<Uint8List, CaptureFailure>> preview(String fileId, int maxSide);

  Future<Result<void, CaptureFailure>> discard(List<String> fileIds);

  Future<Result<Uint8List, CaptureFailure>> previewDocument(
    String documentId,
    int maxSide,
  );

  Future<Result<void, CaptureFailure>> moveToRecentlyDeleted(String documentId);

  Future<Result<String, CaptureFailure>> finish({
    required String? folderId,
    required String title,
    required List<CapturedPage> pages,
  });
}
