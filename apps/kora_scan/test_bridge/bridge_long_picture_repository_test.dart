import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/data/bridge_document_repository.dart';
import 'package:kora_scan/features/documents/data/memory_document_repository.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/long_picture/data/bridge_long_picture_repository.dart';
import 'package:kora_scan/features/long_picture/domain/long_picture.dart';
import 'package:kora_scan/src/rust/api/engine.dart' show ScanEngine;
import 'package:kora_scan/src/rust/frb_generated.dart';

String _libraryPath() {
  final name = Platform.isMacOS
      ? 'libkora_scan_domain.dylib'
      : Platform.isWindows
      ? 'kora_scan_domain.dll'
      : 'libkora_scan_domain.so';
  return '../../target/debug/$name';
}

void main() {
  late Directory directory;
  late BridgeDocumentRepository documents;
  late BridgeLongPictureRepository pictures;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('kora_scan_long');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    pictures = BridgeLongPictureRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('pages come out as one picture file, and an unknown document is a '
      'typed failure', () async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path, image.path],
    );
    final lease = (created as Ok<ScanDocument, Object>).value;
    final folder = Directory('${directory.path}/out')..createSync();
    final made = await pictures.make(
      ticket: await pictures.newTicket(),
      documentId: lease.id,
      width: LongPictureWidth.narrow,
      gap: true,
      folder: folder.path,
      baseName: 'Lease',
    );
    final picture = (made as Ok<LongPicture, LongPictureFailure>).value;
    expect(picture.pageCount, 2);
    expect(picture.width, LongPictureWidth.narrow.pixels);
    expect(File(picture.path).readAsBytesSync().take(2), [0xFF, 0xD8]);
    final missing = Directory('${directory.path}/none')..createSync();
    expect(
      await pictures.make(
        ticket: await pictures.newTicket(),
        documentId: 'nope',
        width: LongPictureWidth.standard,
        gap: false,
        folder: missing.path,
        baseName: 'Lease',
      ),
      isA<Err<LongPicture, LongPictureFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<LongPictureDocumentMissing>(),
      ),
    );
    expect(missing.listSync(), isEmpty);
  });
}
