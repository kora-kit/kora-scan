import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/document_repository.dart';
import 'package:brick_scan/features/documents/domain/look_preview.dart';

import 'package:brick_scan/features/documents/domain/page_card.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';

class MemoryDocumentRepository implements DocumentRepository {
  new({this.loadFailure, this.unreadablePaths = const {}, this.detected});

  static const pageWidth = 120;
  static const pageHeight = 160;

  static const maxTitleLength = 80;
  static final Uint8List blankPage = Uint8List.fromList(const [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x02,
    0x00,
    0x00,
    0x00,
    0x90,
    0x77,
    0x53,
    0xDE,
    0x00,
    0x00,
    0x00,
    0x0C,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0xF8,
    0xFF,
    0xFF,
    0x3F,
    0x00,
    0x05,
    0xFE,
    0x02,
    0xFE,
    0x0D,
    0xEF,
    0x46,
    0xB8,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);

  DocumentFailure? loadFailure;
  DocumentFailure? previewFailure;
  Future<void> Function(LookPreview preview)? beforePreview;
  final List<LookPreview> previews = [];
  static const memoryInkThreshold = 128;
  final Set<String> unreadablePaths;
  final PageCorners? detected;
  final Map<String, ScanDocument> _documents = {};
  final Map<String, List<ScanPage>> _pages = {};
  int _nextId = 0;

  String _id() => 'memory-${_nextId++}';

  ScanDocument? documentById(String id) => _documents[id];

  void place(ScanDocument document) => _documents[document.id] = document;

  ScanDocument? takeDocument(String id) => _documents.remove(id);

  @override
  Future<Result<List<ScanDocument>, DocumentFailure>> listDocuments(
    String? folderId,
  ) async {
    final failure = loadFailure;
    if (failure != null) return Err(failure);
    return Ok([
      for (final document in _documents.values.toList().reversed)
        if (document.folderId == folderId) document,
    ]);
  }

  @override
  Future<Result<ScanDocument, DocumentFailure>> createFromImages({
    required String? folderId,
    required String title,
    required List<String> imagePaths,
  }) async {
    if (imagePaths.any(unreadablePaths.contains)) {
      return const Err(DocumentImageUnreadable());
    }
    final trimmed = title.trim();
    if (trimmed.isEmpty || trimmed.length > maxTitleLength) {
      return const Err(DocumentInvalidTitle());
    }
    final document = ScanDocument(
      id: _id(),
      folderId: folderId,
      title: trimmed,
      pageCount: imagePaths.length,
      changedAt: DateTime.utc(2026),
      titleIsDefault: true,
    );
    _documents[document.id] = document;
    _pages[document.id] = [
      for (var i = 0; i < imagePaths.length; i++)
        ScanPage(
          id: _id(),
          position: i,
          width: pageWidth,
          height: pageHeight,
          corners: detected,
          look: PageLook.cleanColour,
          quarterTurns: 0,
        ),
    ];
    return Ok(document);
  }

  @override
  Future<Result<ScanDocument, DocumentFailure>> addImages({
    required String documentId,
    required List<String> imagePaths,
  }) async {
    final document = _documents[documentId];
    if (document == null) return const Err(DocumentNotFound());
    if (imagePaths.any(unreadablePaths.contains)) {
      return const Err(DocumentImageUnreadable());
    }
    final pages = _pages[documentId]!;
    for (final _ in imagePaths) {
      pages.add(
        ScanPage(
          id: _id(),
          position: pages.length,
          width: pageWidth,
          height: pageHeight,
          corners: null,
          look: PageLook.original,
          quarterTurns: 0,
        ),
      );
    }
    final grown = document.copyWith(pageCount: pages.length);
    _documents[documentId] = grown;
    return Ok(grown);
  }

  @override
  Future<Result<DocumentDetail, DocumentFailure>> getDocument(String id) async {
    final failure = loadFailure;
    if (failure != null) return Err(failure);
    final document = _documents[id];
    if (document == null) return const Err(DocumentNotFound());
    return Ok(DocumentDetail(document: document, pages: [..._pages[id]!]));
  }

  @override
  Future<Result<ScanDocument, DocumentFailure>> renameDocument(
    String id,
    String title,
  ) async {
    final document = _documents[id];
    if (document == null) return const Err(DocumentNotFound());
    final trimmed = title.trim();
    if (trimmed.isEmpty || trimmed.length > maxTitleLength) {
      return const Err(DocumentInvalidTitle());
    }
    return Ok(
      _documents[id] = document.copyWith(title: trimmed, titleIsDefault: false),
    );
  }

  @override
  Future<Result<void, DocumentFailure>> deleteDocument(String id) async {
    if (_documents.remove(id) == null) return const Err(DocumentNotFound());
    _pages.remove(id);
    return const Ok(null);
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setLook(
    String pageId,
    PageLook look,
  ) async => _changePage(pageId, (page) => page.copyWith(look: look));

  @override
  Future<Result<ScanPage, DocumentFailure>> setPageSize(
    String pageId,
    PageSize? size,
  ) async => _changePage(pageId, (page) => page.copyWith(pageSize: size));

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> splitFacingPages(
    String pageId, {
    required double splitAt,
    required bool rightFirst,
  }) async {
    for (final pages in _pages.values) {
      final index = pages.indexWhere((page) => page.id == pageId);
      if (index < 0) continue;
      final page = pages[index];
      if (page.fromPdf) return const Err(DocumentPdfPageFixed());
      if (splitAt < 0.05 || splitAt > 0.95) {
        return const Err(DocumentInvalidCorners());
      }
      pages
        ..removeAt(index)
        ..insertAll(index, [
          page.copyWith(id: _id()),
          page.copyWith(id: _id()),
        ]);
      for (final (position, item) in pages.indexed) {
        pages[position] = item.copyWith(position: position);
      }
      return Ok(List.of(pages));
    }
    return const Err(DocumentPageNotFound());
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> setCardLayout(
    String documentId,
    CardLayout layout, {
    required PageSize paper,
  }) async {
    final pages = _pages[documentId];
    if (pages == null) return const Err(DocumentNotFound());
    if (cardLayoutOf(pages) == layout) return Ok(List.of(pages));
    final next = switch (layout) {
      CardLayout.sidePerPage => _sides(pages),
      CardLayout.oneSheet => _sheets(pages, paper),
    };
    if (next.length == pages.length) {
      return Err(
        DocumentUnexpected(
          layout == CardLayout.sidePerPage
              ? 'scan.page.no_card_back'
              : 'scan.document.no_card_sides',
        ),
      );
    }
    final placed = [
      for (final (position, page) in next.indexed)
        page.copyWith(position: position),
    ];
    _pages[documentId] = placed;
    _documents[documentId] = _documents[documentId]!.copyWith(
      pageCount: placed.length,
    );
    return Ok(List.of(placed));
  }

  List<ScanPage> _sides(List<ScanPage> pages) => [
    for (final page in pages)
      if (page.card?.back case final back?) ...[
        page.copyWith(
          id: _id(),
          card: null,
          pageSize: PageSize.idCard,
          quarterTurns: 0,
          trim: null,
        ),
        page.copyWith(
          id: _id(),
          card: null,
          pageSize: PageSize.idCard,
          quarterTurns: 0,
          trim: null,
          width: back.width,
          height: back.height,
          corners: back.corners,
        ),
      ] else
        page,
  ];

  List<ScanPage> _sheets(List<ScanPage> pages, PageSize paper) {
    bool side(ScanPage page) =>
        page.card == null && !page.fromPdf && page.pageSize == PageSize.idCard;
    final next = <ScanPage>[];
    var index = 0;
    while (index < pages.length) {
      final page = pages[index];
      final other = pages.elementAtOrNull(index + 1);
      if (other != null && side(page) && side(other)) {
        next.add(
          page.copyWith(
            id: _id(),
            pageSize: null,
            quarterTurns: 0,
            trim: null,
            card: PageCard(
              paper: paper,
              back: CardBack(
                width: other.width,
                height: other.height,
                corners: other.corners,
              ),
            ),
          ),
        );
        index += 2;
      } else {
        next.add(page);
        index += 1;
      }
    }
    return next;
  }

  List<PageCode> codes = const [];

  @override
  Future<Result<List<PageCode>, DocumentFailure>> readCodes(
    String pageId,
  ) async {
    final known = _pages.values.any(
      (pages) => pages.any((page) => page.id == pageId),
    );
    return known ? Ok(codes) : const Err(DocumentPageNotFound());
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> rotatePage(
    String pageId, {
    int quarterTurns = 1,
  }) async => _changePage(
    pageId,
    (page) =>
        page.copyWith(quarterTurns: (page.quarterTurns + quarterTurns) % 4),
  );

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> rotatePages(
    String documentId,
    List<String> pageIds, {
    required int quarterTurns,
  }) async {
    final pages = _pages[documentId];
    if (pages == null) return const Err(DocumentNotFound());
    final chosen = pageIds.toSet();
    if (!chosen.every((id) => pages.any((page) => page.id == id))) {
      return const Err(DocumentPageNotFound());
    }
    final turned = [
      for (final page in pages)
        if (chosen.contains(page.id))
          page.copyWith(quarterTurns: (page.quarterTurns + quarterTurns) % 4)
        else
          page,
    ];
    _pages[documentId] = turned;
    return Ok([...turned]);
  }

  Result<ScanPage, DocumentFailure> _changePage(
    String pageId,
    ScanPage Function(ScanPage page) change,
  ) {
    for (final pages in _pages.values) {
      final index = pages.indexWhere((page) => page.id == pageId);
      if (index >= 0) return Ok(pages[index] = change(pages[index]));
    }
    return const Err(DocumentPageNotFound());
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> reorderPages(
    String documentId,
    List<String> pageIds,
  ) async {
    final pages = _pages[documentId];
    if (pages == null) return const Err(DocumentNotFound());
    final byId = {for (final page in pages) page.id: page};
    final reordered = [
      for (final (index, id) in pageIds.indexed)
        byId[id]!.copyWith(position: index),
    ];
    _pages[documentId] = reordered;
    return Ok([...reordered]);
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> deletePage(
    String documentId,
    String pageId,
  ) async {
    final pages = _pages[documentId];
    if (pages == null) return const Err(DocumentNotFound());
    if (!pages.any((page) => page.id == pageId)) {
      return const Err(DocumentPageNotFound());
    }
    if (pages.length == 1) return const Err(DocumentLastPage());
    final left = [
      for (final (index, page)
          in pages.where((page) => page.id != pageId).indexed)
        page.copyWith(position: index),
    ];
    _pages[documentId] = left;
    _documents[documentId] = _documents[documentId]!.copyWith(
      pageCount: left.length,
    );
    return Ok([...left]);
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderPage(
    String pageId,
    int maxSide,
  ) async {
    final known = _pages.values.any(
      (pages) => pages.any((page) => page.id == pageId),
    );
    return known ? Ok(blankPage) : const Err(DocumentPageNotFound());
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderOriginal(
    String pageId,
    int maxSide,
  ) => renderPage(pageId, maxSide);

  @override
  Future<Result<PageCorners?, DocumentFailure>> detectEdges(
    String pageId,
  ) async {
    final known = _pages.values.any(
      (pages) => pages.any((page) => page.id == pageId),
    );
    return known ? Ok(detected) : const Err(DocumentPageNotFound());
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderBackOriginal(
    String pageId,
    int maxSide,
  ) async =>
      _back(pageId) == null ? const Err(DocumentPageNotFound()) : Ok(blankPage);

  @override
  Future<Result<PageCorners?, DocumentFailure>> detectBackEdges(
    String pageId,
  ) async =>
      _back(pageId) == null ? const Err(DocumentPageNotFound()) : Ok(detected);

  @override
  Future<Result<ScanPage, DocumentFailure>> setBackCorners(
    String pageId,
    PageCorners? corners,
  ) async {
    final back = _back(pageId);
    if (back == null) return const Err(DocumentPageNotFound());
    if (corners != null &&
        cornerProblem(back.width, back.height, corners) != null) {
      return const Err(DocumentInvalidCorners());
    }
    return _changePage(
      pageId,
      (page) => page.copyWith(
        card: page.card?.copyWith(back: back.copyWith(corners: corners)),
      ),
    );
  }

  void makeCard(String documentId, PageCard card) {
    final pages = _pages[documentId];
    if (pages == null || pages.isEmpty) return;
    pages[0] = pages[0].copyWith(card: card);
  }

  void makePdfPage(String documentId, int position) {
    final pages = _pages[documentId];
    if (pages == null || position >= pages.length) return;
    pages[position] = pages[position].copyWith(fromPdf: true);
  }

  CardBack? _back(String pageId) => _pages.values
      .expand((pages) => pages)
      .where((page) => page.id == pageId)
      .firstOrNull
      ?.card
      ?.back;

  @override
  Future<Result<ScanPage, DocumentFailure>> setCorners(
    String pageId,
    PageCorners? corners,
  ) async {
    if (corners != null &&
        cornerProblem(pageWidth, pageHeight, corners) != null) {
      return const Err(DocumentInvalidCorners());
    }
    return _changePage(pageId, (page) {
      final trim = page.trim;
      final keeps =
          trim == null ||
          trimProblem(
                width: page.width,
                height: page.height,
                corners: corners,
                trim: trim,
              ) ==
              null;
      return page.copyWith(corners: corners, trim: keeps ? trim : null);
    });
  }

  static const minTrimPixels = 32.0;

  @override
  Future<Result<ScanPage, DocumentFailure>> setAdjustments(
    String pageId, {
    required int brightness,
    required int contrast,
  }) async {
    if (!_adjustable(brightness, contrast)) {
      return const Err(DocumentUnexpected('scan.page.invalid_adjustment'));
    }
    final page = _find(pageId);
    if (page == null) return const Err(DocumentPageNotFound());
    if (page.fromPdf) return const Err(DocumentPdfPageFixed());
    return _changePage(
      pageId,
      (page) => page.copyWith(brightness: brightness, contrast: contrast),
    );
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> setDocumentAdjustments(
    String documentId, {
    required int brightness,
    required int contrast,
  }) async {
    if (!_adjustable(brightness, contrast)) {
      return const Err(DocumentUnexpected('scan.page.invalid_adjustment'));
    }
    final pages = _pages[documentId];
    if (pages == null) return const Err(DocumentNotFound());
    if (pages.every((page) => page.fromPdf)) {
      return const Err(DocumentPdfPageFixed());
    }
    for (final (index, page) in pages.indexed) {
      if (page.fromPdf) continue;
      pages[index] = page.copyWith(brightness: brightness, contrast: contrast);
    }
    return Ok([...pages]);
  }

  @override
  Future<Result<LookPreview, DocumentFailure>> previewLook(
    String pageId, {
    required PageLook look,
    required int maxSide,
    LookAdjustment? adjustment,
  }) async {
    final failure = previewFailure;
    if (failure != null) return Err(failure);
    final page = _find(pageId);
    if (page == null) return const Err(DocumentPageNotFound());
    if (page.fromPdf) return const Err(DocumentPdfPageFixed());
    if (page.card != null && adjustment == null) {
      return const Err(DocumentUnexpected('scan.page.card_sheet'));
    }
    final preview = LookPreview(
      look: look,
      image: blankPage,
      adjustment: adjustment,
      inkThreshold: adjustment == null && look == PageLook.blackWhite
          ? memoryInkThreshold
          : null,
    );
    previews.add(preview);
    await beforePreview?.call(preview);
    return Ok(preview);
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setTrim(
    String pageId,
    PageTrim? trim,
  ) async {
    final page = _find(pageId);
    if (page == null) return const Err(DocumentPageNotFound());
    if (page.fromPdf) return const Err(DocumentPdfPageFixed());
    if (page.card != null) {
      return const Err(DocumentUnexpected('scan.page.card_sheet'));
    }
    final kept = trim == null || trim.isWhole ? null : trim;
    if (kept != null) {
      switch (trimProblem(
        width: page.width,
        height: page.height,
        corners: page.corners,
        trim: kept,
      )) {
        case TrimProblem.tooSmall:
          return const Err(DocumentTrimTooSmall());
        case TrimProblem.outsidePage:
          return const Err(DocumentInvalidTrim());
        case null:
          break;
      }
    }
    return _changePage(pageId, (page) => page.copyWith(trim: kept));
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderUntrimmed(
    String pageId,
    int maxSide,
  ) => renderPage(pageId, maxSide);

  @override
  TrimProblem? trimProblem({
    required int width,
    required int height,
    required PageCorners? corners,
    required PageTrim trim,
  }) {
    final values = [trim.x, trim.y, trim.width, trim.height];
    if (values.any((value) => !value.isFinite) ||
        trim.x < 0 ||
        trim.y < 0 ||
        trim.width <= 0 ||
        trim.height <= 0 ||
        trim.right > 1 + 1e-6 ||
        trim.bottom > 1 + 1e-6) {
      return TrimProblem.outsidePage;
    }
    final (straightWidth, straightHeight) = switch (corners) {
      null => (width.toDouble(), height.toDouble()),
      final corners => (
        ((corners.topRight - corners.topLeft).distance +
                (corners.bottomRight - corners.bottomLeft).distance) /
            2,
        ((corners.bottomLeft - corners.topLeft).distance +
                (corners.bottomRight - corners.topRight).distance) /
            2,
      ),
    };
    bool readable(double share, double side) =>
        share >= minTrimShare && share * side >= minTrimPixels;
    return readable(trim.width, straightWidth) &&
            readable(trim.height, straightHeight)
        ? null
        : TrimProblem.tooSmall;
  }

  static bool _adjustable(int brightness, int contrast) =>
      brightness >= -100 &&
      brightness <= 100 &&
      contrast >= -100 &&
      contrast <= 100;

  ScanPage? _find(String pageId) => _pages.values
      .expand((pages) => pages)
      .where((page) => page.id == pageId)
      .firstOrNull;

  @override
  CornerProblem? cornerProblem(int width, int height, PageCorners corners) {
    final points = [for (final corner in Corner.values) corners[corner]];
    final inside = points.every(
      (p) => p.dx >= 0 && p.dy >= 0 && p.dx < width && p.dy < height,
    );
    if (!inside) return CornerProblem.outsideImage;
    var area = 0.0;
    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      final c = points[(i + 2) % points.length];
      final turn =
          (b.dx - a.dx) * (c.dy - b.dy) - (b.dy - a.dy) * (c.dx - b.dx);
      if (turn <= 0) return CornerProblem.notConvex;
      area += a.dx * b.dy - b.dx * a.dy;
    }
    return area / 2 < width * height / 100 ? CornerProblem.tooSmall : null;
  }
}
