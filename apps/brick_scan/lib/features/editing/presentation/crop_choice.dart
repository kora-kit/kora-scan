import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'crop_choice.g.dart';

enum CropTool { corners, trim }

@Riverpod(keepAlive: true)
class LastCrop extends _$LastCrop {
  @override
  CropTool build() => CropTool.corners;

  CropTool get last => state;

  set last(CropTool tool) => state = tool;
}

List<CropTool> cropOrder(CropTool last) => [
  last,
  for (final tool in CropTool.values)
    if (tool != last) tool,
];

Future<void> chooseCrop(
  BuildContext context,
  WidgetRef ref, {
  required String documentId,
  required ScanPage page,
}) async {
  if (plainScanOnly(page) != null) {
    await context.push(AppRoutes.cornersPath(documentId, page.id));
    return;
  }
  final l10n = AppLocalizations.of(context);
  final tool = await BrickActionSheet.show<CropTool>(
    context: context,
    title: l10n.cropChoiceTitle,
    cancelLabel: l10n.editingCancel,
    actions: [
      for (final tool in cropOrder(ref.read(lastCropProvider)))
        switch (tool) {
          CropTool.corners => BrickSheetAction(
            value: tool,
            label: l10n.pageAdjustCorners,
            icon: Icons.crop_rounded,
          ),
          CropTool.trim => BrickSheetAction(
            value: tool,
            label: l10n.editingTrim,
            icon: Icons.crop_free_rounded,
          ),
        },
    ],
  );
  if (tool == null || !context.mounted) return;
  ref.read(lastCropProvider.notifier).last = tool;
  await context.push(switch (tool) {
    CropTool.corners => AppRoutes.cornersPath(documentId, page.id),
    CropTool.trim => AppRoutes.trimPath(documentId, page.id),
  });
}
