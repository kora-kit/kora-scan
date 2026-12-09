import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SaveScansList extends ConsumerWidget {
  const new({required this.details, super.key});

  final List<DocumentDetail> details;

  Future<void> _review(
    BuildContext context,
    WidgetRef ref,
    DocumentDetail detail,
  ) async {
    final id = detail.document.id;
    await context.push(AppRoutes.reviewLocation(id));
    ref.invalidate(documentControllerProvider(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return BrickTileGrid<DocumentDetail>(
      items: details,
      keyOf: (detail) => detail.document.id,
      labelOf: (detail) => l10n.saveScanTile(
        detail.document.title,
        l10n.libraryPages(detail.document.pageCount),
      ),
      aspectRatio: 3 / 4,
      onOpen: (detail) => _review(context, ref, detail),
      onToggle: (detail) => _review(context, ref, detail),
      tileBuilder: (_, detail) => _ScanTile(detail: detail),
    );
  }
}

class _ScanTile extends ConsumerWidget {
  const new({required this.detail});

  final DocumentDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = detail.pages.firstOrNull;
    final preview = first == null
        ? null
        : ref.watch(pagePreviewProvider(first));
    return BrickMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: switch (preview) {
        AsyncData(value: Ok(:final value)) => MemoryImage(value),
        _ => null,
      },
      caption: detail.document.title,
    );
  }
}
