import 'package:brick_scan/features/incoming/domain/incoming_files.dart';
import 'package:flutter_test/flutter_test.dart';

const _jpegHead = [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10];
const _pngHead = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00];
final List<int> _pdfHead = '%PDF-1.7\n'.codeUnits;

IncomingItem _inspect(List<int> head, {int length = 1000}) =>
    inspectIncoming(path: '/in/file', name: 'file', length: length, head: head);

void main() {
  test('JPEG and PNG content is taken as a picture whatever the name', () {
    for (final head in [_jpegHead, _pngHead]) {
      expect(
        _inspect(head),
        isA<IncomingFile>().having((f) => f.kind, 'kind', IncomingKind.picture),
      );
    }
  });

  test('PDF content is taken as a PDF even after leading bytes', () {
    for (final head in [
      _pdfHead,
      [0xEF, 0xBB, 0xBF, ..._pdfHead],
    ]) {
      expect(
        _inspect(head),
        isA<IncomingFile>().having((f) => f.kind, 'kind', IncomingKind.pdf),
      );
    }
  });

  test('content that is neither a picture nor a PDF is unsupported', () {
    for (final head in [
      'PK\u0003\u0004'.codeUnits,
      'GIF89a'.codeUnits,
      <int>[],
    ]) {
      expect(
        _inspect(head),
        isA<IncomingRefused>().having(
          (r) => r.refusal,
          'refusal',
          IncomingRefusal.unsupported,
        ),
      );
    }
  });

  test('each kind is refused one byte past its own size limit', () {
    final tooLarge = isA<IncomingRefused>().having(
      (r) => r.refusal,
      'refusal',
      IncomingRefusal.tooLarge,
    );
    expect(
      _inspect(_jpegHead, length: maxIncomingPictureBytes),
      isA<IncomingFile>(),
    );
    expect(_inspect(_jpegHead, length: maxIncomingPictureBytes + 1), tooLarge);
    expect(
      _inspect(_pdfHead, length: maxIncomingPictureBytes + 1),
      isA<IncomingFile>(),
    );
    expect(_inspect(_pdfHead, length: maxIncomingPdfBytes + 1), tooLarge);
  });
}
