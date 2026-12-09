import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/finder/domain/finder_failure.dart';
import 'package:brick_scan/features/finder/domain/finder_repository.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';

class MemoryFinderRepository implements FinderRepository {
  new({Set<String>? imported, Set<String>? dismissed})
    : imported = imported ?? {},
      dismissed = dismissed ?? {};

  static const documentMark = 1;
  static const unreadableMark = 2;
  static const outline = PhotoOutline(
    aspect: 0.75,
    corners: [
      (x: 0.2, y: 0.2),
      (x: 0.8, y: 0.2),
      (x: 0.8, y: 0.8),
      (x: 0.2, y: 0.8),
    ],
  );

  final Set<String> imported;
  final Set<String> dismissed;
  int checks = 0;
  FinderFailure? failure;

  @override
  Future<Result<PhotoOutline?, FinderFailure>> check(Uint8List reduced) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    checks += 1;
    return switch (reduced.firstOrNull) {
      documentMark => const Ok(outline),
      unreadableMark => const Err(FinderPhotoUnreadable()),
      _ => const Ok(null),
    };
  }

  @override
  Future<Result<Set<String>, FinderFailure>> known(
    List<String> photoIds,
  ) async => Ok({
    for (final id in photoIds)
      if (imported.contains(id) || dismissed.contains(id)) id,
  });

  @override
  Future<Result<void, FinderFailure>> mark(
    List<String> photoIds, {
    required bool imported,
  }) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    (imported ? this.imported : dismissed).addAll(photoIds);
    (imported ? dismissed : this.imported).removeAll(photoIds);
    return const Ok(null);
  }

  @override
  Future<Result<int, FinderFailure>> forget() async {
    final count = imported.length + dismissed.length;
    imported.clear();
    dismissed.clear();
    return Ok(count);
  }
}
