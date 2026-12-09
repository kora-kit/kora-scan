import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';

abstract interface class MarkupRepository {
  Future<List<MarkColour>> colours();

  Future<Result<SignPage, MarkupFailure>> page(String pageId);

  Future<Result<List<Marking>, MarkupFailure>> list(String pageId);

  Future<Result<Marking, MarkupFailure>> addStroke({
    required String pageId,
    required MarkingKind kind,
    required String colour,
    required double width,
    required List<MarkPoint> points,
  });

  Future<Result<Marking, MarkupFailure>> addNote({
    required String pageId,
    required String colour,
    required MarkPoint at,
    required String text,
  });

  Future<Result<Marking, MarkupFailure>> update(
    String id, {
    MarkPoint? moveBy,
    String? colour,
    double? width,
    String? note,
  });

  Future<Result<void, MarkupFailure>> delete(String id);
}
