import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/finder/data/bridge_finder_repository.dart';
import 'package:brick_scan/features/finder/domain/finder_failure.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';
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
  late BridgeFinderRepository finder;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_finder');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    finder = BridgeFinderRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('a blank picture is no document and a damaged one is refused by '
      'name', () async {
    final blank = await finder.check(MemoryDocumentRepository.blankPage);
    expect((blank as Ok<PhotoOutline?, FinderFailure>).value, isNull);
    final damaged = await finder.check(Uint8List.fromList([1, 2, 3]));
    expect(
      (damaged as Err<PhotoOutline?, FinderFailure>).failure,
      isA<FinderPhotoUnreadable>(),
    );
  });

  test('more photos than one call carries are marked, known and '
      'forgotten', () async {
    final ids = [for (var i = 0; i < 1100; i++) 'photo-$i'];
    await finder.mark(ids, imported: true);
    await finder.mark(['other'], imported: false);
    final known = await finder.known([...ids, 'other', 'never']);
    expect((known as Ok<Set<String>, FinderFailure>).value, {...ids, 'other'});
    final cleared = await finder.forget();
    expect((cleared as Ok<int, FinderFailure>).value, 1101);
    final after = await finder.known(ids);
    expect((after as Ok<Set<String>, FinderFailure>).value, isEmpty);
  });
}
