import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/archive/data/bridge_archive_repository.dart';
import 'package:brick_scan/features/archive/domain/archive_failure.dart';
import 'package:brick_scan/features/archive/domain/archive_repository.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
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

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(
    () => directory = Directory.systemTemp.createTempSync('brick_scan_archive'),
  );

  tearDown(() => directory.deleteSync(recursive: true));

  Future<ScanEngine> open(String name) => ScanEngine.open(
    databasePath: '${directory.path}/$name.db',
    key: List.filled(32, 7),
  );

  test('a library exported on one device imports on another', () async {
    final source = await open('source');
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    await BridgeDocumentRepository(() async => source).createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final from = BridgeArchiveRepository(() async => source);
    final path = '${directory.path}/all.$archiveExtension';
    final exported = await from.export(
      ticket: await from.newTicket(),
      scope: (folderIds: null, includeUnfiled: true),
      destination: path,
    );
    expect((exported as Ok<ArchiveCounts, ArchiveFailure>).value.documents, 1);

    final target = await open('target');
    final to = BridgeArchiveRepository(() async => target);
    final inspected = await to.inspect(path);
    final contents = (inspected as Ok<ArchiveContents, ArchiveFailure>).value;
    expect(contents.counts.pages, 1);
    final imported = await to.import(ticket: await to.newTicket(), path: path);
    final report = (imported as Ok<ArchiveImportReport, ArchiveFailure>).value;
    expect(report.documents, 1);
    expect(report.refused, 0);
  });

  test('a file that is not an archive is refused', () async {
    final repository = BridgeArchiveRepository(() => open('target'));
    final path = '${directory.path}/note.zip';
    File(path).writeAsStringSync('hello');
    expect(
      await repository.inspect(path),
      isA<Err<ArchiveContents, ArchiveFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<ArchiveNotRecognised>(),
      ),
    );
  });
}
