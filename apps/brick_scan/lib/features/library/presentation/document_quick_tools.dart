import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/presentation/document_menu.dart';
import 'package:brick_scan/features/library/presentation/library_tools.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentQuickTools extends ConsumerWidget {
  const new({
    required this.document,
    required this.folderName,
    this.compact = false,
    super.key,
  });

  final ScanDocument document;
  final String folderName;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: compact ? WrapAlignment.spaceBetween : WrapAlignment.end,
      children: [
        if (!compact)
          BrickIconButton(
            icon: Icons.ios_share_rounded,
            label: l10n.libraryQuickShare(document.title),
            onPressed: () =>
                runLibraryTool(context, ref, LibraryTool.share, document),
          ),
        if (!compact)
          BrickIconButton(
            icon: Icons.draw_outlined,
            label: l10n.libraryQuickSign(document.title),
            onPressed: () =>
                runLibraryTool(context, ref, LibraryTool.sign, document),
          ),
        BrickIconButton(
          icon: Icons.more_horiz_rounded,
          label: l10n.libraryMoreFor(document.title),
          onPressed: () =>
              showDocumentMenu(context, ref, document, folderName: folderName),
        ),
      ],
    );
  }
}
