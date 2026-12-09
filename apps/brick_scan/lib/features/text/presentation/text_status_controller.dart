import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'text_status_controller.g.dart';

typedef TextStatus = ({TextSummary summary, TextRun? run});

@riverpod
Future<Result<TextStatus, TextFailure>> textStatus(
  Ref ref,
  String documentId,
) async {
  final active = ref.watch(textQueueProvider);
  final run = active?.documentId == documentId ? active : null;
  final result = await ref.watch(textRepositoryProvider).status(documentId);
  return switch (result) {
    Ok(:final value) => Ok((summary: value, run: run)),
    Err(:final failure) => Err(failure),
  };
}
