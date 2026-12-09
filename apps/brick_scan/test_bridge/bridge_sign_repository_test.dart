import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/sign/data/bridge_sign_repository.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/domain/sign_placement.dart';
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
  late BridgeSignRepository sign;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_sign');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    sign = BridgeSignRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('a saved drawing is listed and placed on a new signed copy', () async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final lease = (created as Ok<ScanDocument, Object>).value;
    final detail = await documents.getDocument(lease.id);
    final pageId = (detail as Ok<DocumentDetail, Object>).value.pages.single.id;
    final saved = await sign.save([
      [(x: 0, y: 0, pressure: 0.5), (x: 90, y: 20, pressure: 0.5)],
    ]);
    final signature = (saved as Ok<SavedSignature, SignFailure>).value;
    final listed = await sign.list();
    expect((listed as Ok).value, hasLength(1));
    final placed = await sign.place(
      ticket: await sign.newTicket(),
      documentId: lease.id,
      placements: [
        SignPlacement.centred(
          pageId: pageId,
          signatureId: signature.id,
          inkAspect: signature.aspect,
          pageAspect: 160 / 120,
        ),
      ],
      drawing: null,
      title: 'Lease (signed)',
    );
    expect(
      (placed as Ok<ScanDocument, SignFailure>).value.title,
      'Lease (signed)',
    );
    expect(
      await sign.save([[]]),
      isA<Err<SavedSignature, SignFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<SignEmptyDrawing>(),
      ),
    );
  });

  test('a drawing used once signs a copy and is not saved', () async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final lease = (created as Ok<ScanDocument, Object>).value;
    final detail = await documents.getDocument(lease.id);
    final pageId = (detail as Ok<DocumentDetail, Object>).value.pages.single.id;
    final strokes = [
      [(x: 0.0, y: 0.0, pressure: 0.5), (x: 90.0, y: 20.0, pressure: 0.5)],
    ];
    final previewed = await sign.preview(strokes);
    final drawn = (previewed as Ok<DrawnSignature, SignFailure>).value;
    expect(drawn.width, greaterThan(drawn.height));
    final placed = await sign.place(
      ticket: await sign.newTicket(),
      documentId: lease.id,
      placements: [
        SignPlacement.centred(
          pageId: pageId,
          signatureId: null,
          inkAspect: drawn.aspect,
          pageAspect: 160 / 120,
        ),
      ],
      drawing: drawn.strokes,
      title: 'Lease (signed)',
    );
    expect(placed, isA<Ok<ScanDocument, SignFailure>>());
    expect((await sign.list() as Ok).value, isEmpty);
  });

  test('text is drawn as ink, placed on a copy, or refused by name', () async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final lease = (created as Ok<ScanDocument, Object>).value;
    final detail = await documents.getDocument(lease.id);
    final pageId = (detail as Ok<DocumentDetail, Object>).value.pages.single.id;
    final made = await sign.stamp('Paid');
    final stamp = (made as Ok<TextStamp, SignFailure>).value;
    expect(stamp.width, greaterThan(stamp.height));
    final placed = await sign.place(
      ticket: await sign.newTicket(),
      documentId: lease.id,
      placements: [
        SignPlacement.centred(
          pageId: pageId,
          signatureId: null,
          text: stamp.text,
          inkAspect: stamp.aspect,
          pageAspect: 1,
        ),
      ],
      drawing: null,
      title: 'Lease (stamped)',
    );
    expect((placed as Ok<ScanDocument, SignFailure>).value.id, isNot(lease.id));
    final refused = await sign.stamp('承認');
    expect(
      (refused as Err<TextStamp, SignFailure>).failure,
      isA<SignTextUnsupported>(),
    );
    final long = await sign.stamp('a' * 101);
    expect(
      (long as Err<TextStamp, SignFailure>).failure,
      isA<SignTextTooLong>(),
    );
  });
}
