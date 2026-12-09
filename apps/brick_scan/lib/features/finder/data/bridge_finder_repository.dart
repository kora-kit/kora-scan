import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/finder/domain/finder_failure.dart';
import 'package:brick_scan/features/finder/domain/finder_repository.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _batch = 500;

class BridgeFinderRepository implements FinderRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  Future<Result<T, FinderFailure>> _guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.image.damaged' => const FinderPhotoUnreadable(),
        final code => FinderUnexpected(code),
      });
    }
  }

  static Iterable<List<String>> _batches(List<String> ids) sync* {
    for (var start = 0; start < ids.length; start += _batch) {
      final end = start + _batch < ids.length ? start + _batch : ids.length;
      yield ids.sublist(start, end);
    }
  }

  @override
  Future<Result<PhotoOutline?, FinderFailure>> check(Uint8List reduced) =>
      _guard(() async {
        final found = await (await _engine()).checkPhoto(image: reduced);
        final corners = found.corners;
        if (!found.document || corners == null) return null;
        final (width, height) = (found.width, found.height);
        return PhotoOutline(
          aspect: width / height,
          corners: [
            (x: corners.topLeftX / width, y: corners.topLeftY / height),
            (x: corners.topRightX / width, y: corners.topRightY / height),
            (x: corners.bottomRightX / width, y: corners.bottomRightY / height),
            (x: corners.bottomLeftX / width, y: corners.bottomLeftY / height),
          ],
        );
      });

  @override
  Future<Result<Set<String>, FinderFailure>> known(List<String> photoIds) =>
      _guard(() async {
        final engine = await _engine();
        return {
          for (final batch in _batches(photoIds))
            ...await engine.knownPhotos(photoIds: batch),
        };
      });

  @override
  Future<Result<void, FinderFailure>> mark(
    List<String> photoIds, {
    required bool imported,
  }) => _guard(() async {
    final engine = await _engine();
    for (final batch in _batches(photoIds)) {
      await engine.markPhotos(photoIds: batch, imported: imported);
    }
  });

  @override
  Future<Result<int, FinderFailure>> forget() =>
      _guard(() async => await (await _engine()).forgetPhotos());
}
