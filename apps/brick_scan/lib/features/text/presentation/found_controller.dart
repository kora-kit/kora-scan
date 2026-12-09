import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'found_controller.g.dart';

typedef FoundMatch = ({ScanPage page, FoundLine line});

@riverpod
Future<Result<List<FoundMatch>, TextFailure>> foundMatches(
  Ref ref,
  String documentId,
  String query,
) async {
  final detail = await ref.watch(documentControllerProvider(documentId).future);
  final listed = switch (detail) {
    Ok(:final value) => value.pages,
    Err() => null,
  };
  if (listed == null) return const Err(TextDocumentMissing());
  final pages = {for (final page in listed) page.id: page};
  final result = await ref
      .watch(textRepositoryProvider)
      .find(documentId, query);
  return switch (result) {
    Ok(:final value) => Ok([
      for (final line in value)
        if (pages[line.pageId] case final page?) (page: page, line: line),
    ]),
    Err(:final failure) => Err(failure),
  };
}
