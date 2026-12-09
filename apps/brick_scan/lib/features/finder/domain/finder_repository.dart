import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/finder/domain/finder_failure.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';

abstract interface class FinderRepository {
  Future<Result<PhotoOutline?, FinderFailure>> check(Uint8List reduced);

  Future<Result<Set<String>, FinderFailure>> known(List<String> photoIds);

  Future<Result<void, FinderFailure>> mark(
    List<String> photoIds, {
    required bool imported,
  });

  Future<Result<int, FinderFailure>> forget();
}
