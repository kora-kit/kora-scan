import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ExportTextState = ({int done, int total, bool reading, bool none});

ExportTextState? watchExportText(WidgetRef ref, List<String> documentIds) {
  if (documentIds.length != 1) return null;
  return switch (ref.watch(textStatusProvider(documentIds.single))) {
    AsyncData(value: Ok(:final value)) => (
      done: value.summary.done,
      total: value.summary.total,
      reading:
          value.summary.stage == TextStage.reading ||
          value.summary.stage == TextStage.waiting,
      none:
          value.summary.done == 0 &&
          value.summary.stage != TextStage.reading &&
          value.summary.stage != TextStage.waiting,
    ),
    _ => null,
  };
}
