import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/capture_repository.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';

class MemoryCaptureRepository implements CaptureRepository {
  new({
    this.unreadablePaths = const {},
    DateTime Function()? clock,
    List<CapturedPage> pending = const [],
  }) : _clock = clock ?? (() => DateTime.utc(2026)),
       _pending = [...pending];

  final Set<String> unreadablePaths;
  final DateTime Function() _clock;
  final List<CapturedPage> _pending;
  final List<({String? folderId, String title, List<String> fileIds})>
  finished = [];
  int _next = 0;

  ({int index, CapturedPage page})? _removed;

  Set<String> get held => {for (final page in _pending) page.fileId};

  Set<String> get stored => {...held, ?_removed?.page.fileId};

  @override
  Future<Result<CapturedPage, CaptureFailure>> store(
    String imagePath, {
    required String? folderId,
    String? replacing,
  }) async {
    if (unreadablePaths.contains(imagePath)) {
      return const Err(CaptureUnreadable());
    }
    final index = replacing == null
        ? _pending.length
        : _pending.indexWhere((page) => page.fileId == replacing);
    if (index < 0) return const Err(CaptureNotFound());
    final page = CapturedPage(
      fileId: 'capture-${_next++}',
      folderId: folderId,
      detected: found,
      width: pageWidth,
      height: pageHeight,
      capturedAt: _clock(),
    );
    if (replacing == null) {
      _pending.add(page);
    } else {
      _pending[index] = page;
    }
    return Ok(page);
  }

  @override
  Future<Result<List<CapturedPage>, CaptureFailure>> pending() async =>
      Ok(List.unmodifiable(_pending));

  @override
  Future<Result<Uint8List, CaptureFailure>> preview(
    String fileId,
    int maxSide,
  ) async => held.contains(fileId)
      ? Ok(MemoryDocumentRepository.blankPage)
      : const Err(CaptureNotFound());

  static const pageWidth = 600;
  static const pageHeight = 800;

  PageCorners? found;

  @override
  Future<Result<CapturedPage, CaptureFailure>> setCorners(
    String fileId,
    PageCorners? corners,
  ) async {
    final index = _pending.indexWhere((page) => page.fileId == fileId);
    if (index < 0) return const Err(CaptureNotFound());
    final page = _pending[index];
    final outside =
        corners != null &&
        Corner.values.any((corner) {
          final point = corners[corner];
          return point.dx < 0 ||
              point.dy < 0 ||
              point.dx > page.width ||
              point.dy > page.height;
        });
    if (outside) {
      return const Err(CaptureUnexpected('scan.page.invalid_corners'));
    }
    return Ok(_pending[index] = page.copyWith(detected: corners));
  }

  @override
  Future<Result<PageCorners?, CaptureFailure>> detectEdges(
    String fileId,
  ) async => held.contains(fileId) ? Ok(found) : const Err(CaptureNotFound());

  @override
  Future<Result<void, CaptureFailure>> discard(List<String> fileIds) async {
    if (!fileIds.every(held.contains)) return const Err(CaptureNotFound());
    _pending.removeWhere((page) => fileIds.contains(page.fileId));
    return const Ok(null);
  }

  @override
  Future<Result<void, CaptureFailure>> remove(String fileId) async {
    final index = _pending.indexWhere((page) => page.fileId == fileId);
    if (index < 0) return const Err(CaptureNotFound());
    _removed = (index: index, page: _pending.removeAt(index));
    return const Ok(null);
  }

  @override
  Future<Result<void, CaptureFailure>> restore(String fileId) async {
    final removed = _removed;
    if (removed == null || removed.page.fileId != fileId) {
      return const Err(CaptureNotFound());
    }
    _removed = null;
    _pending.insert(removed.index.clamp(0, _pending.length), removed.page);
    return const Ok(null);
  }

  @override
  Future<Result<void, CaptureFailure>> finaliseRemoved() async {
    _removed = null;
    return const Ok(null);
  }

  final Map<String, List<PageCode>> codes = {};

  @override
  Future<Result<List<PageCode>, CaptureFailure>> readCodes(
    String fileId,
  ) async => held.contains(fileId)
      ? Ok(codes[fileId] ?? const [])
      : const Err(CaptureNotFound());

  final Set<String> movedToRecentlyDeleted = {};

  final Set<String> _made = {};

  bool _kept(String documentId) =>
      _made.contains(documentId) &&
      !movedToRecentlyDeleted.contains(documentId);

  @override
  Future<Result<Uint8List, CaptureFailure>> previewDocument(
    String documentId,
    int maxSide,
  ) async => _kept(documentId)
      ? Ok(MemoryDocumentRepository.blankPage)
      : const Err(CaptureNotFound());

  @override
  Future<Result<void, CaptureFailure>> moveToRecentlyDeleted(
    String documentId,
  ) async {
    if (!_kept(documentId)) return const Err(CaptureNotFound());
    movedToRecentlyDeleted.add(documentId);
    return const Ok(null);
  }

  final List<({PageSize paper, String front, String? back})> cards = [];
  PageCorners? outline;
  bool dark = false;
  bool glare = false;
  bool blurred = false;
  int framesRead = 0;
  Future<void>? reading;

  @override
  Future<Result<PreviewReading, CaptureFailure>> readPreview(
    PreviewFrame frame,
  ) async {
    framesRead++;
    await reading;
    return Ok(
      PreviewReading(
        outline: outline,
        dark: dark,
        glare: glare,
        blurred: blurred,
      ),
    );
  }

  @override
  Future<Result<List<CapturedPage>, CaptureFailure>> reorder(
    List<String> fileIds,
  ) async {
    final byId = {for (final page in _pending) page.fileId: page};
    final sorted = [...fileIds]..sort();
    final held = [...byId.keys]..sort();
    if (sorted.join('\u0000') != held.join('\u0000')) {
      return const Err(CaptureNotFound());
    }
    _pending
      ..clear()
      ..addAll([for (final id in fileIds) byId[id]!]);
    return Ok(List.unmodifiable(_pending));
  }

  @override
  Future<Result<String, CaptureFailure>> finishCard({
    required String? folderId,
    required String title,
    required PageSize paper,
    required CapturedPage front,
    required CapturedPage? back,
  }) async {
    final made = await finish(
      folderId: folderId,
      title: title,
      pages: [front, ?back],
    );
    if (made case Ok()) {
      cards.add((paper: paper, front: front.fileId, back: back?.fileId));
    }
    return made;
  }

  final List<({String documentId, List<String> fileIds, PageLook look})> added =
      [];

  @override
  Future<Result<String, CaptureFailure>> addToDocument({
    required String documentId,
    required List<CapturedPage> pages,
    PageLook look = PageLook.cleanColour,
  }) async {
    final ids = [for (final page in pages) page.fileId];
    if (ids.isEmpty || !ids.every(held.contains)) {
      return const Err(CaptureNotFound());
    }
    _pending.removeWhere((page) => ids.contains(page.fileId));
    added.add((documentId: documentId, fileIds: ids, look: look));
    return Ok(documentId);
  }

  final List<PageLook> looks = [];
  final List<List<PageCorners?>> finishedCorners = [];
  final List<({Set<int> facing, bool rightFirst, PageSize? size})> shapes = [];

  @override
  Future<Result<String, CaptureFailure>> finish({
    required String? folderId,
    required String title,
    required List<CapturedPage> pages,
    PageLook look = PageLook.cleanColour,
    Set<int> facing = const {},
    bool rightFirst = false,
    PageSize? size,
  }) async {
    looks.add(look);
    shapes.add((facing: facing, rightFirst: rightFirst, size: size));
    final ids = [for (final page in pages) page.fileId];
    if (ids.isEmpty || !ids.every(held.contains)) {
      return const Err(CaptureNotFound());
    }
    _pending.removeWhere((page) => ids.contains(page.fileId));
    finished.add((folderId: folderId, title: title, fileIds: ids));
    finishedCorners.add([for (final page in pages) page.detected]);
    final id = 'document-${finished.length}';
    _made.add(id);
    return Ok(id);
  }
}
