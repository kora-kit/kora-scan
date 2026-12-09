import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_reading.g.dart';

@riverpod
Future<Result<List<PageReading>, DocumentFailure>> documentReading(
  Ref ref,
  String documentId,
) async {
  final detail = await ref.watch(documentControllerProvider(documentId).future);
  final status = await ref.watch(textStatusProvider(documentId).future);
  final states = switch (status) {
    Ok(:final value) => {
      for (final page in value.summary.pages) page.pageId: page.state,
    },
    Err() => const <String, PageTextState>{},
  };
  final repository = ref.watch(textRepositoryProvider);
  switch (detail) {
    case Err(:final failure):
      return Err(failure);
    case Ok(:final value):
      final readings = <PageReading>[];
      for (final page in value.pages) {
        final lines = switch (await repository.pageText(page.id)) {
          Ok(:final value) => value,
          Err() => const <PageLine>[],
        };
        readings.add((
          page: page,
          state: _state(states[page.id]),
          lines: lines,
        ));
      }
      return Ok(readings);
  }
}

ReadState _state(PageTextState? state) => switch (state) {
  PageTextState.done => ReadState.ready,
  PageTextState.stopped => ReadState.stopped,
  PageTextState.failed => ReadState.failed,
  _ => ReadState.waiting,
};
