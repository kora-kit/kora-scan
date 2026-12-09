import 'dart:async';

import 'package:brick_scan/features/export/domain/export_job.dart';
import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/presentation/export_controller.dart';
import 'package:brick_scan/features/export/presentation/export_options_controller.dart';
import 'package:brick_scan/features/export/presentation/export_text_state.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

ExportPaper chosenPaper(BuildContext context, ExportOptions options) =>
    options.paper ??
    ExportPaper.defaultFor(Localizations.localeOf(context).countryCode);

class ExportBar extends ConsumerWidget {
  const new({required this.seed, required this.items, super.key});

  final ExportSeed seed;
  final List<ExportJobItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final options = ref.watch(exportOptionsControllerProvider(seed));
    final text = watchExportText(ref, seed.documentIds);
    final blocked = options.format.needsText && (text?.none ?? false);
    final controller = ref.read(
      exportControllerProvider(seed.documentIds.join(',')).notifier,
    );
    void run(ExportDestination destination) => unawaited(
      controller.run(
        items: items,
        options: destination == ExportDestination.print
            ? options.copyWith(password: null, targetBytes: null)
            : options,
        paper: chosenPaper(context, options),
        destination: destination,
        pageMarker: l10n.exportTextPageMarker('{page}'),
      ),
    );
    final canPrint = options.format == ExportFormat.pdf && items.length == 1;
    return Padding(
      padding: EdgeInsets.only(top: spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (blocked) ...[
            _Reason(text: l10n.exportNoText),
            SizedBox(height: spacing.sm),
          ],
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              BrickButton(
                label: l10n.exportShare,
                icon: Icons.ios_share_rounded,
                expand: true,
                onPressed: blocked ? null : () => run(ExportDestination.share),
              ),
              BrickButton(
                label: l10n.exportSave,
                icon: Icons.save_alt_rounded,
                variant: BrickButtonVariant.tonal,
                expand: true,
                onPressed: blocked ? null : () => run(ExportDestination.save),
              ),
              if (canPrint)
                BrickButton(
                  label: l10n.exportPrint,
                  icon: Icons.print_outlined,
                  variant: BrickButtonVariant.quiet,
                  expand: true,
                  onPressed: () => run(ExportDestination.print),
                ),
            ],
          ),
          if (canPrint &&
              (options.password != null || options.targetBytes != null)) ...[
            SizedBox(height: spacing.sm),
            _Reason(text: l10n.exportPrintNote),
          ],
        ],
      ),
    );
  }
}

class _Reason extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Text(
      text,
      textAlign: TextAlign.center,
      style: tokens.typography.footnote.copyWith(color: tokens.colors.muted),
    );
  }
}
