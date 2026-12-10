import 'dart:io';
import 'dart:ui' as ui;

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_picture_converter.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/editing/domain/adjust_preview.dart';
import 'package:brick_scan/features/library/data/bridge_library_repository.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/library/domain/library_repository.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_scan/src/rust/api/engine.dart' show ScanEngine;
import 'package:brick_scan/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

String _libraryPath() {
  final name = Platform.isMacOS
      ? 'libbrick_scan_domain.dylib'
      : Platform.isWindows
      ? 'brick_scan_domain.dll'
      : 'libbrick_scan_domain.so';
  return '../../target/debug/$name';
}

T _ok<T>(Result<T, DocumentFailure> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('$failure'),
};

int _crc(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc & 1 == 1 ? 0xEDB88320 ^ (crc >> 1) : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

List<int> _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  final length = ByteData(4)..setUint32(0, data.length);
  final check = ByteData(4)..setUint32(0, _crc(body));
  return [
    ...length.buffer.asUint8List(),
    ...body,
    ...check.buffer.asUint8List(),
  ];
}

int _flat(int x, int y) => 200;

int _written(int x, int y) {
  final word = x > 20 && x < 180 && y > 20 && y < 280 && y % 9 < 3;
  return word ? 40 + x % 30 : 150 + (x + y) % 90;
}

Future<ui.Image> _decoded(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

Future<Uint8List> _pixels(ui.Image image, {List<double>? matrix}) async {
  final recorder = ui.PictureRecorder();
  final paint = ui.Paint();
  if (matrix != null) paint.colorFilter = ui.ColorFilter.matrix(matrix);
  ui.Canvas(recorder).drawImage(image, ui.Offset.zero, paint);
  final drawn = await recorder.endRecording().toImage(
    image.width,
    image.height,
  );
  final data = await drawn.toByteData();
  return data!.buffer.asUint8List();
}

Uint8List _greyPage(
  int width,
  int height, {
  int Function(int, int) shade = _flat,
}) {
  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8);
  final rows = [
    for (var y = 0; y < height; y++) ...[
      0,
      for (var x = 0; x < width; x++) shade(x, y),
    ],
  ];
  return Uint8List.fromList([
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    ..._chunk('IHDR', header.buffer.asUint8List()),
    ..._chunk('IDAT', ZLibCodec().encode(rows)),
    ..._chunk('IEND', const []),
  ]);
}

void main() {
  late Directory directory;
  late BridgeDocumentRepository repository;
  late Future<ScanEngine> opened;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_documents');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    opened = engine;
    repository = BridgeDocumentRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  String image(String name) {
    final file = File('${directory.path}/$name.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    return file.path;
  }

  test(
    'pictures added to a scan follow its pages, whole and unchanged',
    () async {
      final scan = _ok<ScanDocument>(
        await repository.createFromImages(
          folderId: null,
          title: 'Lease',
          imagePaths: [image('a')],
        ),
      );
      final grown = _ok<ScanDocument>(
        await repository.addImages(
          documentId: scan.id,
          imagePaths: [image('b'), image('c')],
        ),
      );
      expect(grown.pageCount, 3);
      final pages = _ok<DocumentDetail>(await repository.getDocument(scan.id))
          .pages;
      expect(pages.map((p) => p.position), [0, 1, 2]);
      expect(pages.map((p) => p.look), everyElement(PageLook.original));
      expect(pages.map((p) => p.corners), everyElement(isNull));
    },
  );

  test('imported images become a scan whose pages can be edited', () async {
    final scan = _ok<ScanDocument>(
      await repository.createFromImages(
        folderId: null,
        title: 'Lease',
        imagePaths: [image('a'), image('b')],
      ),
    );
    final pages = _ok<DocumentDetail>(await repository.getDocument(scan.id))
        .pages;
    expect(pages.map((p) => p.look), everyElement(PageLook.original));
    expect(pages.map((p) => p.corners), everyElement(isNull));
    final page = pages.first.id;
    for (final look in PageLook.values) {
      expect(_ok(await repository.setLook(page, look)).look, look);
    }
    for (final size in <PageSize?>[...PageSize.values, null]) {
      expect(_ok(await repository.setPageSize(page, size)).pageSize, size);
    }
    expect(_ok(await repository.rotatePage(page)).quarterTurns, 1);
    final turned = _ok(
      await repository.rotatePages(scan.id, [
        pages[0].id,
        pages[1].id,
      ], quarterTurns: 3),
    );
    expect(turned.map((p) => p.quarterTurns), [0, 3]);
    final reordered = _ok(
      await repository.reorderPages(scan.id, [pages[1].id, pages[0].id]),
    );
    expect(reordered.map((p) => p.id), [pages[1].id, pages[0].id]);
    final preview = _ok(await repository.renderPage(page, 256));
    expect(preview.take(2), [0xFF, 0xD8]);
    final split = _ok(
      await repository.splitFacingPages(
        pages[1].id,
        splitAt: 0.5,
        rightFirst: false,
      ),
    );
    expect(split, hasLength(3));
    expect(_ok(await repository.readCodes(split.first.id)), isEmpty);
    expect(split.map((p) => p.id), isNot(contains(pages[1].id)));
    expect(_ok(await repository.listDocuments(null)).single.pageCount, 3);
  });

  test('a HEIC photo is imported through its converted picture', () async {
    final heic = File('${directory.path}/photo.heic')
      ..writeAsBytesSync([0, 0, 0, 24, ...'ftypheic'.codeUnits, 0, 0, 0, 0]);
    final pictures = MemoryPictureConverter(
      converts: {heic.path: image('converted')},
    );
    final converting = BridgeDocumentRepository(
      () => opened,
      pictures: pictures,
    );
    final scan = _ok<ScanDocument>(
      await converting.createFromImages(
        folderId: null,
        title: 'Photo',
        imagePaths: [image('a'), heic.path],
      ),
    );
    expect(scan.pageCount, 2);
    expect(pictures.asked, hasLength(2));
    expect(pictures.released, hasLength(1));
  });

  test('a HEIC photo nothing could convert is refused as unreadable', () async {
    final heic = File('${directory.path}/photo.heic')
      ..writeAsBytesSync([0, 0, 0, 24, ...'ftypheic'.codeUnits, 0, 0, 0, 0]);
    final pictures = MemoryPictureConverter();
    final result = await BridgeDocumentRepository(
      () => opened,
      pictures: pictures,
    ).createFromImages(folderId: null, title: 'Photo', imagePaths: [heic.path]);
    expect(
      (result as Err<ScanDocument, DocumentFailure>).failure,
      isA<DocumentImageUnreadable>(),
    );
    expect(pictures.released, isEmpty);
    expect(_ok(await repository.listDocuments(null)), isEmpty);
  });

  test('a file that is not an image is refused and nothing is kept', () async {
    final text = File('${directory.path}/notes.txt')
      ..writeAsStringSync('only words');
    final result = await repository.createFromImages(
      folderId: null,
      title: 'Notes',
      imagePaths: [image('a'), text.path],
    );
    expect(result, isA<Err<ScanDocument, DocumentFailure>>());
    expect(
      (result as Err<ScanDocument, DocumentFailure>).failure,
      isA<DocumentImageUnreadable>(),
    );
    expect(_ok(await repository.listDocuments(null)), isEmpty);
  });

  test('corner checks and the original preview come from the engine', () async {
    final scan = _ok<ScanDocument>(
      await repository.createFromImages(
        folderId: null,
        title: 'Lease',
        imagePaths: [image('a')],
      ),
    );
    final page = _ok<DocumentDetail>(await repository.getDocument(scan.id))
        .pages
        .single;
    expect((page.width, page.height), (1, 1));
    expect(_ok(await repository.detectEdges(page.id)), isNull);
    expect(_ok(await repository.renderOriginal(page.id, 64)).take(2), [
      0xFF,
      0xD8,
    ]);
    final whole = PageCorners.wholeImage(120, 160);
    expect(repository.cornerProblem(120, 160, whole), isNull);
    expect(
      repository.cornerProblem(
        120,
        160,
        whole
            .moved(Corner.topLeft, const Offset(119, 0))
            .moved(Corner.topRight, Offset.zero),
      ),
      CornerProblem.notConvex,
    );
  });

  test('brightness, contrast and trim go through the engine and come back '
      'on the page, and refusals come back by name', () async {
    final file = File('${directory.path}/grey.png')
      ..writeAsBytesSync(_greyPage(200, 300));
    final scan = _ok<ScanDocument>(
      await repository.createFromImages(
        folderId: null,
        title: 'Lease',
        imagePaths: [file.path, file.path],
      ),
    );
    final pages = _ok<DocumentDetail>(await repository.getDocument(scan.id))
        .pages;
    final page = pages.first;
    final lighter = _ok(
      await repository.setAdjustments(page.id, brightness: 40, contrast: -20),
    );
    expect((lighter.brightness, lighter.contrast), (40, -20));
    final every = _ok(
      await repository.setDocumentAdjustments(
        scan.id,
        brightness: 10,
        contrast: 30,
      ),
    );
    expect(every.map((p) => (p.brightness, p.contrast)), [(10, 30), (10, 30)]);
    const trim = PageTrim(x: 0.25, y: 0.25, width: 0.5, height: 0.5);
    final whole = _ok(await repository.renderPage(page.id, 4096));
    expect(_ok(await repository.setTrim(page.id, trim)).trim, trim);
    final trimmed = _ok(await repository.renderPage(page.id, 4096));
    expect(trimmed.length, lessThan(whole.length));
    expect(
      await repository.setTrim(
        page.id,
        const PageTrim(x: 0, y: 0, width: 0.05, height: 0.05),
      ),
      isA<Err<Object, DocumentFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<DocumentTrimTooSmall>(),
      ),
    );
    expect(
      repository.trimProblem(
        width: 200,
        height: 300,
        corners: null,
        trim: const PageTrim(x: 0.9, y: 0, width: 0.5, height: 0.5),
      ),
      TrimProblem.outsidePage,
    );
    expect(_ok(await repository.setTrim(page.id, null)).trim, isNull);
  });

  test('every look previews without being saved, and the live matrix gives '
      'the picture the engine makes for the same brightness and '
      'contrast', () async {
    final file = File('${directory.path}/written.png')
      ..writeAsBytesSync(_greyPage(200, 300, shade: _written));
    final scan = _ok<ScanDocument>(
      await repository.createFromImages(
        folderId: null,
        title: 'Letter',
        imagePaths: [file.path],
      ),
    );
    final page = _ok<DocumentDetail>(await repository.getDocument(scan.id))
        .pages
        .single;
    _ok(await repository.setCorners(page.id, null));
    for (final look in PageLook.values) {
      final base = _ok(
        await repository.previewLook(page.id, look: look, maxSide: 160),
      );
      expect(base.look, look);
      expect(base.inkThreshold != null, look == PageLook.blackWhite);
      final tones = await _decoded(base.image);
      expect(tones.height, 160);
      for (final wanted in [
        adjustmentOf(0, 0),
        adjustmentOf(35, -20),
        adjustmentOf(-70, 55),
        adjustmentOf(100, 100),
        adjustmentOf(-100, -100),
        adjustmentOf(5, 5),
      ]) {
        final exact = _ok(
          await repository.previewLook(
            page.id,
            look: look,
            maxSide: 160,
            adjustment: wanted,
          ),
        );
        expect(exact.adjustment, wanted);
        final engine = await _pixels(await _decoded(exact.image));
        final live = await _pixels(
          tones,
          matrix: lookMatrix(wanted, inkThreshold: base.inkThreshold),
        );
        var worst = 0;
        for (var index = 0; index < engine.length; index++) {
          final gap = (engine[index] - live[index]).abs();
          if (gap > worst) worst = gap;
        }
        expect(worst, lessThanOrEqualTo(1), reason: '$look $wanted');
      }
    }
    final stored = _ok<DocumentDetail>(await repository.getDocument(scan.id))
        .pages
        .single;
    expect(
      (stored.look, stored.brightness, stored.contrast),
      (page.look, 0, 0),
    );
  });

  test('a default title follows removed pages and pins stay put', () async {
    final l10n = AppLocalizationsEn();
    await (await opened).setPageWords(words: l10n.pageWords());
    final scan = _ok<ScanDocument>(
      await repository.createFromImages(
        folderId: null,
        title: 'Scan 9 Dec, ${l10n.documentsPageCount(2)}',
        imagePaths: [image('a'), image('b')],
      ),
    );
    expect(scan.titleIsDefault, isTrue);
    final pages = _ok<DocumentDetail>(await repository.getDocument(scan.id))
        .pages;
    _ok(await repository.deletePage(scan.id, pages.first.id));
    final after = _ok<DocumentDetail>(await repository.getDocument(scan.id));
    expect(after.document.title, 'Scan 9 Dec, ${l10n.documentsPageCount(1)}');
    final library = BridgeLibraryRepository(() => opened);
    final previous = await library.pinDocuments([scan.id], pinned: true);
    expect(previous, isA<Ok<List<PinState>, LibraryFailure>>());
    final pinned = _ok<DocumentDetail>(await repository.getDocument(scan.id));
    expect(pinned.document.pinnedAt, isNotNull);
  });
}
