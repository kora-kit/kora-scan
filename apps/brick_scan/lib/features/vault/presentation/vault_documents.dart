import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class VaultDocuments extends ConsumerWidget {
  const new({required this.folderId, required this.folderName, super.key});

  final String? folderId;
  final String folderName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final documents = switch (ref.watch(
      folderDocumentsControllerProvider(folderId),
    )) {
      AsyncData(value: Ok(:final value)) => value,
      _ => const <ScanDocument>[],
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surfaceContainer,
        border: Border(top: BorderSide(color: tokens.colors.outline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: documents.isEmpty
                ? Center(
                    child: BrickEmptyState(
                      icon: Icons.document_scanner_outlined,
                      title: l10n.documentsEmptyTitle,
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(tokens.spacing.md),
                    itemCount: documents.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: tokens.spacing.sm),
                    itemBuilder: (_, index) =>
                        _DocumentCard(document: documents[index]),
                  ),
          ),
          _BottomBar(
            folderId: folderId,
            folderName: folderName,
            count: documents.length,
          ),
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const new({required this.document});

  final ScanDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final colors = tokens.colors;
    return BrickCard(
      key: ValueKey(document.id),
      semanticLabel: document.title,
      onTap: () => context.push(AppRoutes.documentPath(document.id)),
      padding: EdgeInsets.all(tokens.spacing.sm + tokens.spacing.xs),
      child: Row(
        children: [
          Container(
            width: tokens.spacing.iconTile,
            height: tokens.spacing.iconTile + tokens.spacing.sm,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: tokens.radius.small,
              border: Border.all(color: colors.outline),
            ),
            child: Text(
              l10n.docKindPdf,
              style: tokens.typography.mono.copyWith(color: colors.primary),
            ),
          ),
          SizedBox(width: tokens.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.heading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                SizedBox(height: tokens.spacing.xs),
                Wrap(
                  spacing: tokens.spacing.sm,
                  runSpacing: tokens.spacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BrickBadge(
                      label: l10n.docPagesShort(document.pageCount),
                      mono: true,
                    ),
                    Text(
                      l10n.docChanged(document.changedAt),
                      style: tokens.typography.mono.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.north_east_rounded, color: colors.muted),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const new({
    required this.folderId,
    required this.folderName,
    required this.count,
  });

  final String? folderId;
  final String folderName;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surfaceRaised,
        border: Border(top: BorderSide(color: tokens.colors.outline)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spacing.md,
          tokens.spacing.sm,
          tokens.spacing.md,
          tokens.spacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.vaultDocsSummary(count).toUpperCase(),
                style: tokens.typography.mono.copyWith(
                  color: tokens.colors.muted,
                ),
              ),
            ),
            BrickIconButton(
              icon: Icons.file_open_outlined,
              label: l10n.vaultImport,
              onPressed: () => context.push(
                AppRoutes.folderLocation(id: folderId, name: folderName),
              ),
            ),
            SizedBox(width: tokens.spacing.xs),
            BrickButton(
              label: l10n.vaultScanDocument,
              icon: Icons.add_rounded,
              onPressed: () =>
                  context.push(AppRoutes.captureLocation(folderId)),
            ),
          ],
        ),
      ),
    );
  }
}
