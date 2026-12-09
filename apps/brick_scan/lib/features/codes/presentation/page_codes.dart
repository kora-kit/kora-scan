import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'page_codes.g.dart';

@riverpod
Future<Result<List<PageCode>, DocumentFailure>> pageCodes(
  Ref ref,
  String pageId,
) => ref.read(documentRepositoryProvider).readCodes(pageId);
