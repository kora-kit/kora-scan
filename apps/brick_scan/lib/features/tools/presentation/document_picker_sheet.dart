import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/library/domain/library_entries.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/domain/title_fold.dart';
import 'package:brick_scan/features/library/presentation/document_thumbnail.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

sealed class DocumentPick {
  const new();
}

final class PickedDocument extends DocumentPick {
  const new(this.document);

  final ScanDocument document;
}

final class PickedScan extends DocumentPick {
  const new();
}

final class PickedImport extends DocumentPick {
  const new();
}

class DocumentPickerSheet extends ConsumerStatefulWidget {
  const new({required this.tool, super.key});

  final ScanTool tool;

  static Future<DocumentPick?> show(BuildContext context, ScanTool tool) =>
      BrickBottomSheet.show<DocumentPick>(
        context: context,
        title: AppLocalizations.of(context).toolsPickDocument,
        closeLabel: AppLocalizations.of(context).libraryCancel,
        builder: (_) => DocumentPickerSheet(tool: tool),
      );

  @override
  ConsumerState<DocumentPickerSheet> createState() => _PickerState();
}

class _PickerState extends ConsumerState<DocumentPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final entries = ref.watch(libraryEntriesProvider(const EveryDocument()));
    final documents = switch (entries) {
      AsyncData(value: Ok(:final value)) => [
        for (final entry in value)
          if (entry is DocumentEntry) entry.document,
      ],
      _ => null,
    };
    if (entries case AsyncData(value: Err(:final failure))) {
      return BrickStatusBanner(
        message: l10n.documentFailure(failure),
        tone: BrickTone.danger,
        icon: Icons.error_outline_rounded,
      );
    }
    if (documents == null) {
      return BrickProgress(label: l10n.toolsPickLoading, spinner: true);
    }
    if (documents.isEmpty) return const _NoDocuments();
    final wanted = foldTitle(_query.trim());
    final shown = [
      for (final document in documents)
        if (foldTitle(document.title).contains(wanted)) document,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickSearchField(
          hint: l10n.toolsPickSearch,
          clearLabel: l10n.toolsSearchClear,
          onChanged: (text) => setState(() => _query = text),
        ),
        SizedBox(height: spacing.sm),
        if (shown.isEmpty)
          BrickEmptyState(title: l10n.toolsPickNoMatch)
        else
          for (final document in shown)
            _PickRow(document: document, tool: widget.tool),
      ],
    );
  }
}

class _PickRow extends StatelessWidget {
  const new({required this.document, required this.tool});

  final ScanDocument document;
  final ScanTool tool;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final usable = tool.accepts(pageCount: document.pageCount);
    final detail = usable
        ? l10n.libraryPages(document.pageCount)
        : l10n.toolsPickNeedsPages;
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.xs),
      child: Row(
        children: [
          DocumentThumbnail(document: document),
          SizedBox(width: tokens.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.title,
                  style: tokens.typography.body.copyWith(
                    color: usable
                        ? tokens.colors.onSurface
                        : tokens.colors.tertiary,
                  ),
                ),
                Text(
                  detail,
                  style: tokens.typography.footnote.copyWith(
                    color: tokens.colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!usable) {
      return Semantics(
        label: l10n.toolsPickRefused(document.title, detail),
        enabled: false,
        child: ExcludeSemantics(child: row),
      );
    }
    return BrickPressable(
      onTap: () => Navigator.of(context).pop(PickedDocument(document)),
      haptic: BrickHapticKind.selection,
      pressStyle: BrickPressStyle.highlight,
      semanticLabel: l10n.toolsPickRow(document.title),
      borderRadius: tokens.radius.small,
      child: ExcludeSemantics(child: row),
    );
  }
}

class _NoDocuments extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickEmptyState(
      title: l10n.libraryEmptyTitle,
      message: l10n.libraryEmptyMessage,
      icon: Icons.description_outlined,
      action: Wrap(
        alignment: WrapAlignment.center,
        spacing: context.brick.spacing.sm,
        runSpacing: context.brick.spacing.sm,
        children: [
          BrickButton(
            label: l10n.libraryScan,
            icon: Icons.document_scanner_outlined,
            onPressed: () => Navigator.of(context).pop(const PickedScan()),
          ),
          BrickButton(
            label: l10n.libraryImport,
            icon: Icons.file_open_outlined,
            variant: BrickButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(const PickedImport()),
          ),
        ],
      ),
    );
  }
}
