import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/export/domain/export_options.dart';
import 'package:kora_scan/features/export/domain/export_request.dart';
import 'package:kora_scan/features/export/presentation/export_options_controller.dart';
import 'package:kora_scan/features/export/presentation/export_text_state.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ExportTextOptions extends ConsumerWidget {
  const new({required this.seed, super.key});

  final ExportSeed seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final provider = exportOptionsControllerProvider(seed);
    final options = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final text = watchExportText(ref, seed.documentIds);
    final unread = text == null ? 0 : text.total - text.done;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraStatusBanner(
          message: l10n.exportTextNote,
          icon: Icons.info_outline_rounded,
        ),
        if (options.format == ExportFormat.word) ...[
          SizedBox(height: spacing.md),
          KoraListSection(
            children: [
              KoraSwitchItem(
                title: l10n.exportTextWithImages,
                icon: Icons.image_outlined,
                value: options.wordPictures,
                onChanged: (on) =>
                    controller.update((o) => o.copyWith(wordPictures: on)),
              ),
            ],
          ),
        ],
        if (unread > 0 && !(text?.none ?? false)) ...[
          SizedBox(height: spacing.md),
          KoraStatusBanner(
            message: l10n.exportTextUnread(unread),
            tone: KoraTone.warning,
            icon: Icons.warning_amber_rounded,
          ),
          SizedBox(height: spacing.sm),
          KoraRadioGroup<bool>(
            options: [
              KoraRadioOption(
                value: false,
                title: l10n.exportFinishReading,
                subtitle: l10n.exportFinishReadingNote,
              ),
              KoraRadioOption(
                value: true,
                title: l10n.exportWhatIsReady,
                subtitle: l10n.exportWhatIsReadyNote,
              ),
            ],
            value: options.exportWhatIsReady,
            onChanged: (ready) =>
                controller.update((o) => o.copyWith(exportWhatIsReady: ready)),
          ),
        ],
      ],
    );
  }
}
