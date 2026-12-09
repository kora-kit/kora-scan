import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/editing/presentation/save_scan.dart';
import 'package:brick_scan/features/editing/presentation/save_scan_chips.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> saveScans(
  BuildContext context,
  WidgetRef ref,
  String documentIds,
) async {
  final saved = await ref.read(saveScanProvider(documentIds).notifier).save();
  return saved != null;
}

class SaveScanPanel extends ConsumerWidget {
  const new({required this.detail, super.key});

  final DocumentDetail detail;

  Future<void> _addPages(BuildContext context, WidgetRef ref) async {
    final document = detail.document;
    await context.push(
      AppRoutes.captureLocation(document.folderId, documentId: document.id),
    );
    ref.invalidate(documentControllerProvider(document.id));
  }

  Future<void> _eachPage(BuildContext context, WidgetRef ref) async {
    final document = detail.document;
    await context.push(AppRoutes.splitEachLocation(document.id));
    ref.invalidate(documentControllerProvider(document.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final document = detail.document;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.md),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: spacing.sm,
        runSpacing: spacing.xs,
        children: [
          SaveFolderChip(documentIds: document.id, documents: [document]),
          SaveFormatChip(documentIds: document.id, detail: detail),
          CardLayoutChip(documentIds: document.id, detail: detail),
          BrickIconButton(
            icon: Icons.add_a_photo_outlined,
            label: l10n.saveScanAddPages,
            onPressed: () => _addPages(context, ref),
          ),
          if (detail.pages.length > 1)
            BrickIconButton(
              icon: Icons.call_split_rounded,
              label: l10n.saveScanEachPage,
              onPressed: () => _eachPage(context, ref),
            ),
        ],
      ),
    );
  }
}
