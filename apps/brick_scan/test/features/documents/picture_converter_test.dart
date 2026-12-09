import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_picture_converter.dart';
import 'package:brick_scan/features/documents/data/platform_picture_converter.dart';
import 'package:brick_scan/features/documents/domain/picture_converter.dart';
import 'package:flutter_test/flutter_test.dart';

List<int> _container(String brand, {int extra = 64}) => [
  0,
  0,
  0,
  24,
  ...'ftyp'.codeUnits,
  ...brand.codeUnits,
  ...List.filled(extra, 0),
];

Future<(int, int)> _size(Uint8List bytes) async {
  final codec = await instantiateImageCodec(bytes);
  final image = (await codec.getNextFrame()).image;
  return (image.width, image.height);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_pictures');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  String file(String name, List<int> bytes) =>
      (File('${directory.path}/$name')..writeAsBytesSync(bytes)).path;

  test('HEIC and HEIF containers are told apart from other files', () {
    for (final brand in ['heic', 'heix', 'hevc', 'mif1', 'msf1', 'heif']) {
      expect(isHeifHeader(_container(brand)), isTrue, reason: brand);
    }
    expect(isHeifHeader(_container('isom')), isFalse);
    expect(isHeifHeader(_container('avif')), isFalse);
    expect(isHeifHeader(MemoryDocumentRepository.blankPage), isFalse);
    expect(isHeifHeader(const [0, 0, 0, 24, 102, 116, 121]), isFalse);
    expect(isHeifHeader(const []), isFalse);
  });

  test('a picture the phone can decode comes back as a PNG', () async {
    final png = await pictureAsPng(MemoryDocumentRepository.blankPage);
    expect(png, isNotNull);
    expect(png!.sublist(1, 4), 'PNG'.codeUnits);
    expect(await _size(png), await _size(MemoryDocumentRepository.blankPage));
  });

  test('bytes the phone cannot decode are reported, not guessed', () async {
    await expectLater(
      pictureAsPng(Uint8List.fromList(_container('heic'))),
      throwsException,
    );
  });

  test('a picture that is not HEIC is handed on untouched', () async {
    const converter = PlatformPictureConverter();
    final path = file('a.png', MemoryDocumentRepository.blankPage);
    final picture = await converter.readable(path);
    expect(picture.path, path);
    expect(picture.converted, isFalse);
    await converter.release(picture);
    expect(File(path).existsSync(), isTrue);
  });

  test('a HEIC file the phone cannot decode is handed on untouched', () async {
    const converter = PlatformPictureConverter();
    final path = file('a.heic', _container('heic'));
    final picture = await converter.readable(path);
    expect(picture.path, path);
    expect(picture.converted, isFalse);
  });

  test('a HEIC file over the size limit is never decoded', () async {
    const converter = PlatformPictureConverter();
    final path = file('big.heic', _container('heic'));
    final handle = File(path).openSync(mode: FileMode.append)
      ..truncateSync(maxConvertedBytes + 1)
      ..closeSync();
    expect(handle.path, path);
    expect((await converter.readable(path)).converted, isFalse);
  });

  test('a missing file is handed on untouched', () async {
    const converter = PlatformPictureConverter();
    final picture = await converter.readable('${directory.path}/none.heic');
    expect(picture.converted, isFalse);
  });

  test('releasing a converted picture removes its folder only', () async {
    const converter = PlatformPictureConverter();
    final folder = Directory('${directory.path}/made')..createSync();
    final made = file('made/picture.png', MemoryDocumentRepository.blankPage);
    await converter.release(ReadablePicture(made, converted: true));
    expect(folder.existsSync(), isFalse);
    expect(directory.existsSync(), isTrue);
  });

  test('the stand-in converter records what it was asked', () async {
    final converter = MemoryPictureConverter(converts: {'/a.heic': '/a.png'});
    final made = await converter.readable('/a.heic');
    final kept = await converter.readable('/b.jpg');
    expect((made.path, made.converted), ('/a.png', true));
    expect((kept.path, kept.converted), ('/b.jpg', false));
    await converter.release(made);
    await converter.release(kept);
    expect(converter.released, ['/a.png']);
    expect(converter.asked, ['/a.heic', '/b.jpg']);
  });

  test('keeping pictures changes nothing', () async {
    const converter = KeepPictures();
    final picture = await converter.readable('/a.heic');
    expect((picture.path, picture.converted), ('/a.heic', false));
    await converter.release(picture);
  });
}
