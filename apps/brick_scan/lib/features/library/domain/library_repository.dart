import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';

typedef MovedDocument = ({String id, String? previousFolderId});

typedef PinState = ({String id, DateTime? pinnedAt});

typedef RestoredDocument = ({String id, String? folderId, bool folderMissing});

abstract interface class LibraryRepository {
  Future<Result<List<MovedDocument>, LibraryFailure>> moveDocuments(
    List<String> ids,
    String? folderId,
  );

  Future<Result<int, LibraryFailure>> deleteDocuments(List<String> ids);

  Future<Result<List<RestoredDocument>, LibraryFailure>> restoreDocuments(
    List<String> ids,
  );

  Future<Result<List<PinState>, LibraryFailure>> pinDocuments(
    List<String> ids, {
    required bool pinned,
  });

  Future<Result<List<PinState>, LibraryFailure>> restorePins(
    List<PinState> states,
  );

  Future<Result<Uint8List, LibraryFailure>> thumbnail(String documentId);
}
