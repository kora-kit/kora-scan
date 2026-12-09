import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/editing/presentation/save_name_field.dart';
import 'package:brick_scan/features/editing/presentation/save_scan_chips.dart';
import 'package:brick_scan/features/library/presentation/document_thumbnail.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SaveScansList extends StatelessWidget {
  const new({
    required this.documentIds,
    required this.details,
    required this.footer,
    super.key,
  });

  final String documentIds;
  final List<DocumentDetail> details;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return ListView(
      padding: EdgeInsets.all(spacing.md),
      children: [
        footer,
        SizedBox(height: spacing.sm),
        for (final (index, detail) in details.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.sm),
            child: _ScanCard(
              documentIds: documentIds,
              detail: detail,
              number: index + 1,
              count: details.length,
            ),
          ),
      ],
    );
  }
}

class _ScanCard extends ConsumerWidget {
  const new({
    required this.documentIds,
    required this.detail,
    required this.number,
    required this.count,
  });

  final String documentIds;
  final DocumentDetail detail;
  final int number;
  final int count;

  Future<void> _review(BuildContext context, WidgetRef ref) async {
    final id = detail.document.id;
    await context.push(AppRoutes.reviewLocation(id));
    ref.invalidate(documentControllerProvider(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final document = detail.document;
    return BrickCard(
      padding: EdgeInsets.all(tokens.spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DocumentThumbnail(document: document),
              SizedBox(width: tokens.spacing.md),
              Expanded(
                child: Wrap(
                  spacing: tokens.spacing.sm,
                  runSpacing: tokens.spacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.saveScanDocumentOf(number, count),
                      style: tokens.typography.heading.copyWith(
                        color: tokens.colors.onSurface,
                      ),
                    ),
                    BrickBadge(label: l10n.libraryPages(document.pageCount)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.sm),
          SaveNameField(
            key: ValueKey(document.id),
            documentIds: documentIds,
            document: document,
            label: l10n.saveScanNameOf(number),
          ),
          Wrap(
            spacing: tokens.spacing.xs,
            children: [
              BrickChip(
                label: l10n.saveScanReviewPages,
                icon: Icons.tune_rounded,
                onTap: () => _review(context, ref),
              ),
              CardLayoutChip(documentIds: documentIds, detail: detail),
            ],
          ),
        ],
      ),
    );
  }
}
