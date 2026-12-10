import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/erase/domain/erase_failure.dart';
import 'package:kora_scan/features/erase/domain/erase_stroke.dart';
import 'package:kora_scan/features/sign/domain/saved_signature.dart';

abstract interface class EraseRepository {
  Future<Result<List<EraseStroke>, EraseFailure>> strokes(String pageId);

  Future<Result<SignPage, EraseFailure>> preview(
    String pageId,
    List<EraseStroke> strokes,
  );

  Future<Result<void, EraseFailure>> save(
    String pageId,
    List<EraseStroke> strokes,
  );
}
