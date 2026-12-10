import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/export/domain/export_options.dart';
import 'package:kora_scan/features/export/domain/export_paper.dart';
import 'package:kora_scan/features/export/domain/size_limit.dart';
import 'package:kora_scan/features/export/presentation/export_bar.dart';
import 'package:kora_scan/features/export/presentation/export_option_rows.dart';
import 'package:kora_scan/features/export/presentation/export_options_controller.dart';
import 'package:kora_scan/features/export/presentation/export_password_sheet.dart';
import 'package:kora_scan/features/export/presentation/export_size_sheet.dart';
import 'package:kora_scan/features/export/presentation/export_text_state.dart';
import 'package:kora_scan/features/export/presentation/export_watermark_sheet.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

String paperName(AppLocalizations l10n, ExportPaper paper) => switch (paper) {
  ExportPaper.fitImage => l10n.exportPaperFit,
  ExportPaper.a4 => l10n.exportPaperA4,
  ExportPaper.letter => l10n.exportPaperLetter,
};

class ExportPdfOptions extends ConsumerWidget {
  const new({required this.seed, super.key});

  final ExportSeed seed;

  Future<void> _pickPaper(
    BuildContext context,
    ExportOptionsController controller,
  ) async {
    final l10n = AppLocalizations.of(context);
    final paper = await KoraActionSheet.show<ExportPaper>(
      context: context,
      title: l10n.exportPageSize,
      cancelLabel: l10n.exportPasswordCancel,
      actions: [
        for (final paper in ExportPaper.values)
          KoraSheetAction(value: paper, label: paperName(l10n, paper)),
      ],
    );
    if (paper != null) controller.update((o) => o.copyWith(paper: paper));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = exportOptionsControllerProvider(seed);
    final options = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final text = watchExportText(ref, seed.documentIds);
    final target = options.targetBytes;
    final watermark = options.watermark;
    return KoraListSection(
      children: [
        ExportValueRow(
          title: l10n.exportPageSize,
          value: paperName(l10n, chosenPaper(context, options)),
          icon: Icons.crop_portrait_rounded,
          hue: KoraHue.cobalt,
          onTap: () => unawaited(_pickPaper(context, controller)),
        ),
        ExportValueRow(
          title: l10n.exportFileSize,
          value: target == null
              ? l10n.exportFullQuality
              : l10n.exportUnderSize(target / bytesPerMegabyte),
          icon: Icons.compress_rounded,
          hue: KoraHue.lagoon,
          onTap: () async {
            final chosen = await ExportSizeSheet.show(context, target);
            if (chosen == null) return;
            controller.update((o) => o.copyWith(targetBytes: chosen.bytes));
          },
        ),
        KoraSwitchItem(
          title: l10n.exportTextLayer,
          subtitle: text != null && text.reading
              ? l10n.exportTextLayerReading(text.done, text.total)
              : null,
          icon: Icons.manage_search_rounded,
          hue: KoraHue.green,
          value: options.textLayer,
          onChanged: text != null && text.reading
              ? null
              : (on) => controller.update((o) => o.copyWith(textLayer: on)),
        ),
        KoraSwitchItem(
          title: l10n.exportMarkings,
          subtitle: l10n.exportMarkingsHint,
          icon: Icons.border_color_outlined,
          hue: KoraHue.amber,
          value: options.markings,
          onChanged: (on) => controller.update((o) => o.copyWith(markings: on)),
        ),
        ExportValueRow(
          title: l10n.exportPasswordRow,
          value: options.password == null
              ? l10n.exportPasswordOff
              : l10n.exportPasswordSet,
          icon: Icons.lock_outline_rounded,
          hue: KoraHue.violet,
          onTap: () async {
            final password = await ExportPasswordSheet.show(context);
            if (password == null) return;
            controller.update((o) => o.copyWith(password: password));
          },
          removeLabel: options.password == null
              ? null
              : l10n.exportPasswordRemove,
          onRemove: () => controller.update((o) => o.copyWith(password: null)),
        ),
        ExportValueRow(
          title: l10n.exportWatermarkRow,
          value: watermark ?? l10n.exportWatermarkNone,
          icon: Icons.branding_watermark_outlined,
          hue: KoraHue.indigo,
          onTap: () async {
            final typed = await ExportWatermarkSheet.show(
              context,
              documentId: seed.documentIds.first,
              initial: watermark ?? '',
            );
            if (typed == null) return;
            controller.update((o) => o.copyWith(watermark: typed));
          },
          removeLabel: watermark == null ? null : l10n.exportWatermarkRemove,
          onRemove: () => controller.update((o) => o.copyWith(watermark: null)),
        ),
      ],
    );
  }
}
