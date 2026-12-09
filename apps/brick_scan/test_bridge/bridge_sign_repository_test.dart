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
import 'package:brick_scan/features/sign/domain/signature_photo.dart';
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

int _crc(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

List<int> _chunk(String kind, List<int> data) {
  final body = [...kind.codeUnits, ...data];
  final framed = ByteData(8)
    ..setUint32(0, data.length)
    ..setUint32(4, _crc(body));
  return [
    ...framed.buffer.asUint8List(0, 4),
    ...body,
    ...framed.buffer.asUint8List(4, 4),
  ];
}

Uint8List _paperPhoto({required bool signed}) {
  const width = 240;
  const height = 150;
  final rows = <int>[];
  for (var y = 0; y < height; y++) {
    rows.add(0);
    for (var x = 0; x < width; x++) {
      final wave = 75 + ((x ~/ 12).isEven ? x % 12 : 12 - x % 12) * 3 - 18;
      final onStroke = signed && x > 60 && x < 180 && (y - wave).abs() < 3;
      rows.add(onStroke ? 35 : 228 - x ~/ 8);
    }
  }
  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8);
  return Uint8List.fromList([
    ...[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
    ..._chunk('IHDR', header.buffer.asUint8List()),
    ..._chunk('IDAT', zlib.encode(rows)),
    ..._chunk('IEND', const []),
  ]);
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

  test(
    'a photographed signature is lifted, kept and refused by name',
    () async {
      final photo = File('${directory.path}/signed.png')
        ..writeAsBytesSync(_paperPhoto(signed: true));
      final blank = File('${directory.path}/blank.png')
        ..writeAsBytesSync(_paperPhoto(signed: false));
      final note = File('${directory.path}/note.txt')
        ..writeAsStringSync('hello');
      PhotoLift of(String path, {InkRegion? region}) => PhotoLift(
        path: path,
        strength: 0.5,
        ink: InkColour.blue,
        region: region,
      );
      final lifted = (await sign.lift(
        of(photo.path),
      ) as Ok<LiftedSignature, SignFailure>).value;
      expect(lifted.width, lessThan(170));
      expect(lifted.region.left, greaterThan(0.15));
      expect(lifted.region.right, lessThan(0.85));
      const half = InkRegion(left: 0, top: 0, right: 0.5, bottom: 1);
      final cropped = (await sign.lift(
        of(photo.path, region: half),
      ) as Ok<LiftedSignature, SignFailure>).value;
      expect(cropped.region.right, lessThanOrEqualTo(0.5));
      expect((await sign.list() as Ok).value, isEmpty);
      final saved = (await sign.importPhoto(
        of(photo.path),
      ) as Ok<SavedSignature, SignFailure>).value;
      expect((saved.width, saved.height), (lifted.width, lifted.height));
      expect(
        (await sign.ink(saved.id) as Ok<Uint8List, SignFailure>).value,
        lifted.ink,
      );
      for (final (path, matcher) in [
        (blank.path, isA<SignNoInk>()),
        (note.path, isA<SignPhotoUnreadable>()),
        ('${directory.path}/gone.png', isA<SignPhotoUnreadable>()),
      ]) {
        for (final result in [
          await sign.lift(of(path)),
          await sign.importPhoto(of(path)),
        ]) {
          expect(
            result,
            isA<Err<Object, SignFailure>>().having(
              (e) => e.failure,
              'failure',
              matcher,
            ),
          );
        }
      }
      expect((await sign.list() as Ok).value, hasLength(1));
    },
  );

  test('a drawing is kept in the ink that was chosen', () async {
    final strokes = [
      [(x: 0.0, y: 0.0, pressure: 0.5), (x: 90.0, y: 20.0, pressure: 0.5)],
    ];
    Future<Uint8List> inkOf(InkColour ink) async {
      final saved = await sign.save(strokes, style: InkStyle(ink: ink));
      final id = (saved as Ok<SavedSignature, SignFailure>).value.id;
      return (await sign.ink(id) as Ok<Uint8List, SignFailure>).value;
    }

    expect(await inkOf(InkColour.black), isNot(await inkOf(InkColour.blue)));
    final bold = await sign.preview(
      strokes,
      style: const InkStyle(strokeWidth: 8),
    );
    final fine = await sign.preview(
      strokes,
      style: const InkStyle(strokeWidth: 2),
    );
    expect(
      (bold as Ok<DrawnSignature, SignFailure>).value.height,
      greaterThan((fine as Ok<DrawnSignature, SignFailure>).value.height),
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
