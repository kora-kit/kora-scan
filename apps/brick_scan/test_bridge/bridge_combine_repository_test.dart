import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/data/bridge_combine_repository.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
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
  late BridgeCombineRepository combine;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_combine');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    combine = BridgeCombineRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  Future<String> scan(String title, int pages) async {
    final images = [
      for (var page = 0; page < pages; page++)
        (File(
          '${directory.path}/$title$page.png',
        )..writeAsBytesSync(MemoryDocumentRepository.blankPage)).path,
    ];
    final created = await documents.createFromImages(
      folderId: null,
      title: title,
      imagePaths: images,
    );
    return switch (created) {
      Ok<ScanDocument, DocumentFailure>(:final value) => value.id,
      Err(:final failure) => throw StateError('$failure'),
    };
  }

  test('merging is refused until the unlock is reported', () async {
    final ids = [await scan('A', 1), await scan('B', 2)];
    Future<Result<ScanDocument, CombineFailure>> merge() async =>
        await combine.merge(
          ticket: await combine.newTicket(),
          documentIds: ids,
          folderId: null,
          title: 'Both',
        );
    expect(
      await merge(),
      isA<Err<ScanDocument, CombineFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<CombineNeedsUnlock>(),
      ),
    );
    await combine.setUnlocked(unlocked: true);
    final merged = await merge();
    expect((merged as Ok<ScanDocument, CombineFailure>).value.pageCount, 3);
  });

  test(
    'ranges are parsed by the engine and split one scan per range',
    () async {
      await combine.setUnlocked(unlocked: true);
      final id = await scan('Lease', 3);
      final ranges = await combine.parseRanges('1-2, 3', 3);
      final parsed = (ranges as Ok).value as List<({int first, int last})>;
      final split = await combine.split(
        ticket: await combine.newTicket(),
        documentId: id,
        parts: [
          for (final (i, range) in parsed.indexed)
            (range: range, title: 'Part ${i + 1}'),
        ],
      );
      final made = (split as Ok<List<ScanDocument>, CombineFailure>).value;
      expect(made.map((d) => d.pageCount), [2, 1]);
      expect(
        await combine.parseRanges('4', 3),
        isA<Err<Object, CombineFailure>>(),
      );
    },
  );
}
