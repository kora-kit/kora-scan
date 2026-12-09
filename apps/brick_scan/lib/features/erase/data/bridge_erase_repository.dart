import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/erase/domain/erase_failure.dart';
import 'package:brick_scan/features/erase/domain/erase_repository.dart';
import 'package:brick_scan/features/erase/domain/erase_stroke.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pageSide = 1600;

class BridgeEraseRepository implements EraseRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  static List<rust.ScanEraseStroke> _sent(List<EraseStroke> strokes) => [
    for (final stroke in strokes)
      rust.ScanEraseStroke(
        width: stroke.width,
        points: Float64List.fromList([
          for (final point in stroke.points) ...[point.x, point.y],
        ]),
      ),
  ];

  Future<Result<T, EraseFailure>> _guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.page.not_found' => const ErasePageMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.page.invalid_corners' => const ErasePageUnreadable(),
        'scan.page.imported_pdf' ||
        'scan.page.card_sheet' => const EraseNotScanned(),
        'scan.retouch.mask_too_large' => const EraseTooLarge(),
        'scan.retouch.invalid' => const EraseInvalid(),
        final code => EraseUnexpected(code),
      });
    }
  }

  @override
  Future<Result<List<EraseStroke>, EraseFailure>> strokes(String pageId) =>
      _guard(() async {
        final stored = await (await _engine()).eraseStrokes(pageId: pageId);
        return [
          for (final stroke in stored)
            EraseStroke(
              width: stroke.width,
              points: [
                for (var i = 0; i + 1 < stroke.points.length; i += 2)
                  (x: stroke.points[i], y: stroke.points[i + 1]),
              ],
            ),
        ];
      });

  @override
  Future<Result<SignPage, EraseFailure>> preview(
    String pageId,
    List<EraseStroke> strokes,
  ) => _guard(() async {
    final bytes = Uint8List.fromList(
      await (await _engine()).previewErase(
        pageId: pageId,
        strokes: _sent(strokes),
        maxSide: _pageSide,
      ),
    );
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final page = SignPage(
      bytes: bytes,
      width: descriptor.width,
      height: descriptor.height,
    );
    descriptor.dispose();
    buffer.dispose();
    return page;
  });

  @override
  Future<Result<void, EraseFailure>> save(
    String pageId,
    List<EraseStroke> strokes,
  ) => _guard(() async {
    await (await _engine()).setErase(pageId: pageId, strokes: _sent(strokes));
  });
}
