import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/library/presentation/document_thumbnail.dart';
import 'package:kora_scan/features/library/presentation/library_tools.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

const List<List<LibraryTool>> _groups = [
  [LibraryTool.share, LibraryTool.sign, LibraryTool.stamps],
  [
    LibraryTool.merge,
    LibraryTool.split,
    LibraryTool.redact,
    LibraryTool.watermark,
    LibraryTool.print,
  ],
  [LibraryTool.pin, LibraryTool.rename, LibraryTool.move, LibraryTool.delete],
];

Future<void> showDocumentMenu(
  BuildContext context,
  WidgetRef ref,
  ScanDocument document, {
  required String folderName,
}) async {
  unawaited(KoraHaptics.selection());
  final tool = await KoraBottomSheet.show<LibraryTool>(
    context: context,
    title: document.title,
    grouped: true,
    closeLabel: AppLocalizations.of(context).libraryCancel,
    builder: (_) => _DocumentMenu(document: document, folderName: folderName),
  );
  if (tool == null || !context.mounted) return;
  await runLibraryTool(context, ref, tool, document);
}

class _DocumentMenu extends StatelessWidget {
  const new({required this.document, required this.folderName});

  final ScanDocument document;
  final String folderName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final headers = [
      l10n.libraryGroupShare,
      l10n.libraryGroupPdf,
      l10n.libraryGroupDocument,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MenuHeader(document: document, folderName: folderName),
        for (var i = 0; i < _groups.length; i++)
          KoraListSection(
            header: headers[i],
            children: [
              for (final tool in _groups[i])
                _ToolRow(tool: tool, document: document),
            ],
          ),
      ],
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const new({required this.document, required this.folderName});

  final ScanDocument document;
  final String folderName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.md),
      child: Row(
        children: [
          KoraPressable(
            semanticLabel: l10n.libraryOpen,
            borderRadius: tokens.radius.card,
            onTap: () => Navigator.of(context).pop(LibraryTool.open),
            child: SizedBox(
              width: tokens.spacing.gridTile,
              height: tokens.spacing.gridTile + tokens.spacing.xl,
              child: DocumentThumbnail(document: document, large: true),
            ),
          ),
          SizedBox(width: tokens.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.libraryMenuSummary(
                    l10n.libraryPages(document.pageCount),
                    folderName,
                  ),
                  style: tokens.typography.subheadline.copyWith(
                    color: tokens.colors.muted,
                  ),
                ),
                SizedBox(height: tokens.spacing.sm),
                KoraButton(
                  label: l10n.libraryOpen,
                  icon: Icons.open_in_new_rounded,
                  size: KoraButtonSize.medium,
                  onPressed: () => Navigator.of(context).pop(LibraryTool.open),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolRow extends StatelessWidget {
  const new({required this.tool, required this.document});

  final LibraryTool tool;
  final ScanDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = tool.availableFor(document);
    final (label, icon) = switch (tool) {
      LibraryTool.open => (l10n.libraryOpen, Icons.open_in_new_rounded),
      LibraryTool.share => (l10n.libraryShareExport, Icons.ios_share_rounded),
      LibraryTool.sign => (l10n.librarySign, Icons.draw_outlined),
      LibraryTool.stamps => (l10n.libraryStamps, Icons.approval_outlined),
      LibraryTool.merge => (l10n.libraryMerge, Icons.merge_type_rounded),
      LibraryTool.split => (l10n.librarySplit, Icons.call_split_rounded),
      LibraryTool.redact => (l10n.libraryRedact, Icons.hide_source_outlined),
      LibraryTool.watermark => (
        l10n.libraryWatermark,
        Icons.branding_watermark,
      ),
      LibraryTool.print => (l10n.libraryPrint, Icons.print_outlined),
      LibraryTool.pin when document.pinnedAt == null => (
        l10n.libraryPin,
        Icons.push_pin_outlined,
      ),
      LibraryTool.pin => (l10n.libraryUnpin, Icons.push_pin_rounded),
      LibraryTool.rename => (l10n.libraryRename, Icons.edit_outlined),
      LibraryTool.move => (l10n.libraryMove, Icons.drive_file_move_outline),
      LibraryTool.select => (l10n.librarySelect, Icons.checklist_rounded),
      LibraryTool.delete => (l10n.libraryDelete, Icons.delete_outline_rounded),
    };
    return KoraListItem(
      title: label,
      icon: icon,
      hue: switch (tool) {
        LibraryTool.open || LibraryTool.share => KoraHue.cobalt,
        LibraryTool.sign => KoraHue.violet,
        LibraryTool.stamps => KoraHue.rose,
        LibraryTool.merge => KoraHue.lagoon,
        LibraryTool.split => KoraHue.green,
        LibraryTool.redact => KoraHue.slate,
        LibraryTool.watermark => KoraHue.indigo,
        LibraryTool.print => KoraHue.amber,
        LibraryTool.pin => KoraHue.amber,
        LibraryTool.rename => KoraHue.cobalt,
        LibraryTool.move => KoraHue.lagoon,
        LibraryTool.select => KoraHue.violet,
        LibraryTool.delete => KoraHue.ember,
      },
      destructive: tool == LibraryTool.delete,
      muted: !available,
      subtitle: available ? null : l10n.librarySplitNeedsPages,
      showChevron: false,
      onTap: available ? () => Navigator.of(context).pop(tool) : null,
    );
  }
}
