import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/text/domain/text_summary.dart';
import 'package:kora_scan/features/text/presentation/text_status_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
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
      return KoraStatusChip(
        label: l10n.textChipReading(summary.done, summary.total),
        icon: Icons.manage_search,
        live: true,
      );
    }
    return switch (summary.stage) {
      TextStage.none => const SizedBox.shrink(),
      TextStage.reading || TextStage.waiting => KoraStatusChip(
        label: l10n.textChipWaiting,
        icon: Icons.hourglass_empty,
      ),
      TextStage.done => KoraStatusChip(
        label: l10n.textChipDone,
        tone: KoraTone.success,
        icon: Icons.check,
      ),
      TextStage.stopped => KoraStatusChip(
        label: l10n.textChipStopped,
        icon: Icons.pause,
      ),
      TextStage.failed => KoraStatusChip(
        label: l10n.textChipFailed,
        tone: KoraTone.warning,
        icon: Icons.warning_amber_outlined,
      ),
    };
  }
}
