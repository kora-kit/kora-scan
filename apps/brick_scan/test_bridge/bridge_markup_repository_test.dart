import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/markup/data/bridge_markup_repository.dart';
import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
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

void main() {
  late Directory directory;
  late BridgeDocumentRepository documents;
  late BridgeMarkupRepository markup;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_markup');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    markup = BridgeMarkupRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  Future<String> page() async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final detail = await documents.getDocument(
      (created as Ok<ScanDocument, Object>).value.id,
    );
    return (detail as Ok<DocumentDetail, Object>).value.pages.single.id;
  }

  test('markings drawn through the bridge are listed, moved and removed, '
      'and every offered colour is accepted', () async {
    final pageId = await page();
    final colours = await markup.colours();
    expect(colours.map((colour) => colour.kind).toSet(), {
      MarkingKind.pen,
      MarkingKind.highlight,
    });
    for (final colour in colours) {
      final drawn = await markup.addStroke(
        pageId: pageId,
        kind: colour.kind,
        colour: colour.name,
        width: 0.01,
        points: const [(x: 0.2, y: 0.2), (x: 0.4, y: 0.2)],
      );
      expect(drawn, isA<Ok<Marking, MarkupFailure>>(), reason: colour.name);
    }
    final noted = await markup.addNote(
      pageId: pageId,
      colour: colours.first.name,
      at: (x: 0.5, y: 0.5),
      text: 'Check the date',
    );
    final note = (noted as Ok<Marking, MarkupFailure>).value;
    final moved = await markup.update(note.id, moveBy: (x: 0.1, y: -0.2));
    final at = (moved as Ok<Marking, MarkupFailure>).value.at!;
    expect(at.x, closeTo(0.6, 1e-9));
    expect(at.y, closeTo(0.3, 1e-9));
    final listed = await markup.list(pageId);
    final all = (listed as Ok<List<Marking>, MarkupFailure>).value;
    expect(all, hasLength(colours.length + 1));
    expect(all.last.note, 'Check the date');
    expect(await markup.delete(note.id), isA<Ok<void, MarkupFailure>>());
    final after = await markup.list(pageId);
    expect(
      (after as Ok<List<Marking>, MarkupFailure>).value,
      hasLength(colours.length),
    );
    final opened = await markup.page(pageId);
    expect(opened, isA<Ok<Object, MarkupFailure>>());
  });

  test('refusals come back by name', () async {
    final pageId = await page();
    Future<MarkupFailure> refused(
      Future<Result<Object?, MarkupFailure>> attempt,
    ) async => (await attempt as Err<Object?, MarkupFailure>).failure;
    expect(
      await refused(
        markup.addNote(
          pageId: pageId,
          colour: 'ink',
          at: (x: 0.5, y: 0.5),
          text: 'x' * (maxNoteCharacters + 1),
        ),
      ),
      isA<MarkupNoteTooLong>(),
    );
    expect(
      await refused(
        markup.addStroke(
          pageId: pageId,
          kind: MarkingKind.pen,
          colour: 'mauve',
          width: 0.01,
          points: const [(x: 0.2, y: 0.2)],
        ),
      ),
      isA<MarkupInvalid>(),
    );
    expect(await refused(markup.delete('missing')), isA<MarkupGone>());
    expect(await refused(markup.list('missing')), isA<MarkupPageMissing>());
  });
}
