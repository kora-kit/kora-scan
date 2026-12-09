import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/markup/domain/markup_repository.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pageSide = 1600;

class BridgeMarkupRepository implements MarkupRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  static MarkingKind _kind(String code) =>
      MarkingKind.values.asNameMap()[code] ?? MarkingKind.pen;

  static Marking _marking(rust.ScanMarking marking) {
    final (x, y) = (marking.x, marking.y);
    return Marking(
      id: marking.id,
      kind: _kind(marking.kind),
      colour: marking.colour,
      width: marking.width,
      points: [
        for (var i = 0; i + 1 < marking.points.length; i += 2)
          (x: marking.points[i], y: marking.points[i + 1]),
      ],
      at: x == null || y == null ? null : (x: x, y: y),
      note: marking.note,
    );
  }

  Future<Result<T, MarkupFailure>> _guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.page.not_found' => const MarkupPageMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.pdf.damaged' ||
        'scan.page.invalid_corners' => const MarkupPageUnreadable(),
        'scan.markup.not_found' => const MarkupGone(),
        'scan.markup.too_many' => const MarkupTooMany(),
        'scan.markup.note_too_long' => const MarkupNoteTooLong(),
        'scan.markup.invalid' => const MarkupInvalid(),
        final code => MarkupUnexpected(code),
      });
    }
  }

  @override
  Future<List<MarkColour>> colours() async => [
    for (final colour in rust.ScanEngine.markingColours())
      MarkColour(
        kind: _kind(colour.kind),
        name: colour.name,
        red: colour.red,
        green: colour.green,
        blue: colour.blue,
      ),
  ];

  @override
  Future<Result<SignPage, MarkupFailure>> page(String pageId) =>
      _guard(() async {
        final bytes = Uint8List.fromList(
          await (await _engine()).renderPageUnmarked(
            pageId: pageId,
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
  Future<Result<List<Marking>, MarkupFailure>> list(String pageId) =>
      _guard(() async {
        final listed = await (await _engine()).listMarkings(pageId: pageId);
        return listed.map(_marking).toList();
      });

  @override
  Future<Result<Marking, MarkupFailure>> addStroke({
    required String pageId,
    required MarkingKind kind,
    required String colour,
    required double width,
    required List<MarkPoint> points,
  }) => _guard(
    () async => _marking(
      await (await _engine()).addStroke(
        pageId: pageId,
        kind: kind.name,
        colour: colour,
        width: width,
        points: [
          for (final point in points) ...[point.x, point.y],
        ],
      ),
    ),
  );

  @override
  Future<Result<Marking, MarkupFailure>> addNote({
    required String pageId,
    required String colour,
    required MarkPoint at,
    required String text,
  }) => _guard(
    () async => _marking(
      await (await _engine()).addNote(
        pageId: pageId,
        colour: colour,
        x: at.x,
        y: at.y,
        text: text,
      ),
    ),
  );

  @override
  Future<Result<Marking, MarkupFailure>> update(
    String id, {
    MarkPoint? moveBy,
    String? colour,
    double? width,
    String? note,
  }) => _guard(
    () async => _marking(
      await (await _engine()).updateMarking(
        id: id,
        moveX: moveBy?.x,
        moveY: moveBy?.y,
        colour: colour,
        width: width,
        note: note,
      ),
    ),
  );

  @override
  Future<Result<void, MarkupFailure>> delete(String id) =>
      _guard(() async => await (await _engine()).deleteMarking(id: id));
}
