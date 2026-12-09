import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentTextChip extends ConsumerWidget {
  const new({required this.documentId, super.key});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = switch (ref.watch(textStatusProvider(documentId))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    if (status == null) return const SizedBox.shrink();
    final summary = status.summary;
    if (status.run != null) {
      return BrickStatusChip(
        label: l10n.textChipReading(summary.done, summary.total),
        icon: Icons.manage_search,
        live: true,
      );
    }
    return switch (summary.stage) {
      TextStage.none => const SizedBox.shrink(),
      TextStage.reading || TextStage.waiting => BrickStatusChip(
        label: l10n.textChipWaiting,
        icon: Icons.hourglass_empty,
      ),
      TextStage.done => BrickStatusChip(
        label: l10n.textChipDone,
        tone: BrickTone.success,
        icon: Icons.check,
      ),
      TextStage.stopped => BrickStatusChip(
        label: l10n.textChipStopped,
        icon: Icons.pause,
      ),
      TextStage.failed => BrickStatusChip(
        label: l10n.textChipFailed,
        tone: BrickTone.warning,
        icon: Icons.warning_amber_outlined,
      ),
    };
  }
}
