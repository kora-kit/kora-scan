import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/library/domain/library_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgeLibraryRepository implements LibraryRepository {
  const new(this._engine);

  static const thumbnailSide = 360;

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<Result<List<MovedDocument>, LibraryFailure>> moveDocuments(
    List<String> ids,
    String? folderId,
  ) => _guard(() async {
    final moved = await (await _engine()).moveDocuments(
      ids: ids,
      folderId: folderId,
    );
    return [
      for (final entry in moved)
        (id: entry.id, previousFolderId: entry.previousFolderId),
    ];
  });

  @override
  Future<Result<int, LibraryFailure>> deleteDocuments(List<String> ids) =>
      _guard(() async => await (await _engine()).deleteDocuments(ids: ids));

  @override
  Future<Result<List<RestoredDocument>, LibraryFailure>> restoreDocuments(
    List<String> ids,
  ) => _guard(() async {
    final restored = await (await _engine()).restoreDocuments(ids: ids);
    return [
      for (final entry in restored)
        (
          id: entry.document.id,
          folderId: entry.document.folderId,
          folderMissing: entry.folderMissing,
        ),
    ];
  });

  @override
  Future<Result<List<PinState>, LibraryFailure>> pinDocuments(
    List<String> ids, {
    required bool pinned,
  }) => _guard(() async {
    final states = await (await _engine()).pinDocuments(
      ids: ids,
      pinned: pinned,
    );
    return states.map(_pinFromRust).toList(growable: false);
  });

  @override
  Future<Result<List<PinState>, LibraryFailure>> restorePins(
    List<PinState> states,
  ) => _guard(() async {
    final restored = await (await _engine()).restorePins(
      states: [
        for (final state in states)
          rust.ScanPinState(
            id: state.id,
            pinnedAt: switch (state.pinnedAt) {
              final at? =>
                at.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond,
              null => null,
            },
          ),
      ],
    );
    return restored.map(_pinFromRust).toList(growable: false);
  });

  static PinState _pinFromRust(rust.ScanPinState state) => (
    id: state.id,
    pinnedAt: switch (state.pinnedAt) {
      final at? => DateTime.fromMillisecondsSinceEpoch(
        at * Duration.millisecondsPerSecond,
        isUtc: true,
      ),
      null => null,
    },
  );

  @override
  Future<Result<Uint8List, LibraryFailure>> thumbnail(String documentId) =>
      _guard(() async {
        final engine = await _engine();
        final detail = await engine.getDocument(id: documentId);
        if (detail.pages.isEmpty) {
          throw const rust.ScanFailure(
            code: 'scan.document.not_found',
            message: '',
          );
        }
        return Uint8List.fromList(
          await engine.renderPage(
            pageId: detail.pages.first.id,
            maxSide: thumbnailSide,
          ),
        );
      });

  Future<Result<T, LibraryFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(_failure(failure.code));
    }
  }

  static LibraryFailure _failure(String code) => switch (code) {
    'scan.document.not_found' => const LibraryDocumentMissing(),
    'scan.folder.not_found' => const LibraryFolderMissing(),
    _ => LibraryUnexpected(code),
  };
}
