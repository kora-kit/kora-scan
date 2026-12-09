import 'package:brick_scan/features/combine/presentation/page_strip.dart';
import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/presentation/export_option_rows.dart';
import 'package:brick_scan/features/export/presentation/export_options_controller.dart';
import 'package:brick_scan/features/export/presentation/export_pages_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ExportImageOptions extends ConsumerWidget {
  const new({required this.seed, super.key});

  final ExportSeed seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final provider = exportOptionsControllerProvider(seed);
    final options = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final single = seed.documentIds.length == 1;
    final pages = single ? watchPages(ref, seed.documentIds.single) : null;
    final chosen = options.pageIds?.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pages != null && pages.isNotEmpty)
          BrickListSection(
            children: [
              ExportValueRow(
                title: l10n.exportPages,
                value: chosen == null
                    ? l10n.exportPagesAll(pages.length)
                    : l10n.exportPagesSome(chosen, pages.length),
                icon: Icons.grid_view_rounded,
                onTap: pages.length < 2
                    ? null
                    : () async {
                        final picked = await ExportPagesSheet.show(
                          context,
                          pages: pages,
                          chosen: options.pageIds,
                        );
                        if (picked == null) return;
                        controller.update(
                          (o) => o.copyWith(
                            pageIds: picked.length == pages.length
                                ? null
                                : picked,
                          ),
                        );
                      },
              ),
            ],
          ),
        SizedBox(height: spacing.md),
        BrickRadioGroup<ImageFileFormat>(
          header: l10n.exportImageType,
          options: [
            BrickRadioOption(
              value: ImageFileFormat.jpeg,
              title: l10n.exportFormatJpeg,
              subtitle: l10n.exportJpegNote,
            ),
            BrickRadioOption(
              value: ImageFileFormat.png,
              title: l10n.exportFormatPng,
              subtitle: l10n.exportPngNote,
            ),
          ],
          value: options.imageFormat,
          onChanged: (format) =>
              controller.update((o) => o.copyWith(imageFormat: format)),
        ),
        SizedBox(height: spacing.md),
        BrickListSection(
          footer: l10n.exportImagesMarkingsNote,
          children: [
            BrickSwitchItem(
              title: l10n.exportMarkings,
              icon: Icons.border_color_outlined,
              value: options.markings,
              onChanged: (on) =>
                  controller.update((o) => o.copyWith(markings: on)),
            ),
          ],
        ),
      ],
    );
  }
}
