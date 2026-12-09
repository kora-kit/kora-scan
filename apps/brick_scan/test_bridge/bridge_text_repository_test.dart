import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/text/data/bridge_text_repository.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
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

List<int> _chunk(String name, List<int> data) {
  final body = [...name.codeUnits, ...data];
  final sizes = ByteData(8)
    ..setUint32(0, data.length)
    ..setUint32(4, _crc(body));
  return [
    ...sizes.buffer.asUint8List(0, 4),
    ...body,
    ...sizes.buffer.asUint8List(4, 4),
  ];
}

Uint8List _whitePage(int side) {
  final header = ByteData(13)
    ..setUint32(0, side)
    ..setUint32(4, side)
    ..setUint8(8, 8);
  final rows = Uint8List(side * (side + 1));
  for (var row = 0; row < side; row++) {
    rows.fillRange(row * (side + 1) + 1, (row + 1) * (side + 1), 255);
  }
  return Uint8List.fromList([
    ...[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
    ..._chunk('IHDR', header.buffer.asUint8List()),
    ..._chunk('IDAT', zlib.encode(rows)),
    ..._chunk('IEND', const []),
  ]);
}

void main() {
  late Directory directory;
  late BridgeTextRepository texts;
  late String documentId;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('brick_scan_text');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    final image = (File(
      '${directory.path}/a.png',
    )..writeAsBytesSync(_whitePage(200))).path;
    final created = await BridgeDocumentRepository(() => engine)
        .createFromImages(folderId: null, title: 'Lease', imagePaths: [image]);
    documentId = switch (created) {
      Ok<ScanDocument, DocumentFailure>(:final value) => value.id,
      Err(:final failure) => throw StateError('$failure'),
    };
    texts = BridgeTextRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('a new document waits to be read, and is done once read', () async {
    final pending = await texts.pending();
    expect((pending as Ok<List<String>, TextFailure>).value, [documentId]);

    final read = await texts.recognise(
      ticket: await texts.newTicket(),
      documentId: documentId,
      stoppedToo: false,
    );
    expect((read as Ok<TextSummary, TextFailure>).value.stage, TextStage.done);
    final status = await texts.status(documentId);
    expect((status as Ok<TextSummary, TextFailure>).value.done, 1);
    final after = await texts.pending();
    expect((after as Ok<List<String>, TextFailure>).value, isEmpty);
  });

  test(
    'a document is found by its title whatever the case, with the word marked',
    () async {
      final found = await texts.search('LEAS');
      final hits = (found as Ok<List<SearchHit>, TextFailure>).value;
      expect(hits.single.document.id, documentId);
      expect(hits.single.titleMarks, [(start: 0, length: 5)]);
      final onPages = await texts.find(documentId, 'lease');
      expect((onPages as Ok<List<FoundLine>, TextFailure>).value, isEmpty);
      final none = await texts.search('zebra');
      expect((none as Ok<List<SearchHit>, TextFailure>).value, isEmpty);
    },
  );

  test(
    'a contact needs read text, and a kept contact becomes a file',
    () async {
      final unread = await texts.proposeContact(documentId);
      expect(
        (unread as Err<ContactCard, TextFailure>).failure,
        isA<TextNotRead>(),
      );
      await texts.recognise(
        ticket: await texts.newTicket(),
        documentId: documentId,
        stoppedToo: false,
      );
      final blank = await texts.proposeContact(documentId);
      expect(
        (blank as Ok<ContactCard, TextFailure>).value,
        const ContactCard(),
      );
      final ideas = await texts.suggestTitles(documentId);
      expect((ideas as Ok<TitleIdeas, TextFailure>).value.headings, isEmpty);

      final out = '${directory.path}/card.vcf';
      final empty = await texts.writeContact(const ContactCard(), out);
      expect(
        (empty as Err<void, TextFailure>).failure,
        isA<TextContactEmpty>(),
      );
      final written = await texts.writeContact(
        const ContactCard(
          name: 'Amelia Hartwell',
          phones: ['+44 20 7946 0958'],
        ),
        out,
      );
      expect(written, isA<Ok<void, TextFailure>>());
      expect(File(out).readAsStringSync(), contains('FN:Amelia Hartwell'));
    },
  );

  test('a missing document is a typed failure', () async {
    final status = await texts.status('missing');
    expect(
      (status as Err<TextSummary, TextFailure>).failure,
      isA<TextDocumentMissing>(),
    );
  });
}
