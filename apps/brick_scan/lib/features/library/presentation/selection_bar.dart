import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/presentation/merge_sheet.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/delete_documents.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

List<ScanDocument> selectedDocuments(WidgetRef ref, Set<String> ids) {
  final all = ref.read(libraryDocumentsProvider(const LibraryScope.every()));
  return switch (all) {
    AsyncData(value: Ok(:final value)) => [
      for (final document in value)
        if (ids.contains(document.id)) document,
    ],
    _ => const [],
  };
}

class SelectionBar extends ConsumerWidget {
  const new({required this.selection, super.key});

  final Set<String> selection;

  void _explain(BuildContext context, String message) => BrickToast.show(
    context,
    message: message,
    icon: Icons.info_outline,
    live: true,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = selection.length;
    final spacing = context.brick.spacing;
    List<ScanDocument> chosen() => selectedDocuments(ref, selection);
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      spacing: spacing.xs,
      runSpacing: spacing.xs,
      children: [
        _Action(
          icon: Icons.drive_file_move_outline,
          label: l10n.libraryActionMove,
          semantic: l10n.libraryMoveCount(count),
          onPressed: count == 0
              ? null
              : () => showMoveDocuments(context, chosen()),
        ),
        _Action(
          icon: Icons.merge_type_rounded,
          label: l10n.libraryActionMerge,
          semantic: l10n.libraryMergeCount(count),
          onPressed: count < 2
              ? () => _explain(context, l10n.libraryMergeNeedsTwo)
              : () => MergeSheet.show(context, chosen().first),
        ),
        _Action(
          icon: Icons.ios_share_rounded,
          label: l10n.libraryActionShare,
          semantic: l10n.libraryShareCount(count),
          onPressed: switch (count) {
            0 => null,
            1 => () => ExportSheet.show(context, chosen().single),
            _ => () => _explain(context, l10n.libraryShareOneAtATime),
          },
        ),
        _Action(
          icon: Icons.delete_outline_rounded,
          label: l10n.libraryActionDelete,
          semantic: l10n.libraryDeleteCount(count),
          danger: true,
          onPressed: count == 0
              ? null
              : () => confirmDeleteDocuments(context, ref, chosen()),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.semantic,
    required this.onPressed,
    this.danger = false,
  });

  final bool danger;
  final IconData icon;
  final String label;
  final String semantic;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semantic,
    excludeSemantics: true,
    button: true,
    enabled: onPressed != null,
    onTap: onPressed,
    child: BrickButton(
      label: label,
      icon: icon,
      size: BrickButtonSize.medium,
      variant: danger
          ? BrickButtonVariant.danger
          : BrickButtonVariant.secondary,
      onPressed: onPressed,
    ),
  );
}
