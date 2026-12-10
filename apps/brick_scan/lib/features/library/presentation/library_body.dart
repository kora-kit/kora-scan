import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_entries_view.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LibraryBody extends ConsumerWidget {
  const new({
    required this.scope,
    required this.folderNames,
    required this.onScan,
    required this.onImport,
    this.leading,
    super.key,
  });

  final LibraryScope scope;
  final Widget? leading;
  final Map<String?, String> folderNames;
  final VoidCallback onScan;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(libraryEntriesProvider(scope));
    final view = ref.watch(libraryViewControllerProvider).value;
    return switch (entries) {
      AsyncData(value: Ok(:final value)) when value.isEmpty => _Empty(
        scope: scope,
        leading: leading,
        onScan: onScan,
        onImport: onImport,
      ),
      AsyncData(value: Ok(:final value)) => LibraryEntriesView(
        entries: value,
        leading: leading,
        layout: view?.layout ?? LibraryLayout.list,
        folderNames: folderNames,
        showFolder: scope is EveryDocument,
        scope: scope,
      ),
      AsyncData(value: Err(:final failure)) => _Failed(
        scope: scope,
        failure: failure,
      ),
      AsyncError() => _Failed(
        scope: scope,
        failure: const DocumentUnexpected('app.unexpected'),
      ),
      AsyncLoading() => const _Placeholders(),
    };
  }
}

class _Placeholders extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Semantics(
      label: AppLocalizations.of(context).libraryLoading,
      child: ListView(
        padding: EdgeInsets.all(spacing.md),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < 6; i++)
            Padding(
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: const BrickSkeletonRow(),
            ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const new({
    required this.scope,
    required this.leading,
    required this.onScan,
    required this.onImport,
  });

  final LibraryScope scope;
  final Widget? leading;
  final VoidCallback onScan;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final (title, message) = switch (scope) {
      EveryDocument() => (l10n.libraryEmptyTitle, l10n.libraryEmptyMessage),
      NoFolder() => (l10n.libraryNoFolderEmptyTitle, null),
      InFolder() => (
        l10n.libraryFolderEmptyTitle,
        l10n.libraryFolderEmptyMessage,
      ),
    };
    final leading = this.leading;
    return ListView(
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      children: [
        ?leading,
        Padding(
          padding: EdgeInsets.all(spacing.lg),
          child: BrickEmptyState(
            icon: Icons.document_scanner_outlined,
            title: title,
            message: message,
            action: Wrap(
              alignment: WrapAlignment.center,
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: [
                BrickButton(
                  label: l10n.libraryScan,
                  icon: Icons.document_scanner_outlined,
                  onPressed: onScan,
                ),
                BrickButton(
                  label: l10n.libraryImport,
                  icon: Icons.file_open_outlined,
                  variant: BrickButtonVariant.secondary,
                  onPressed: onImport,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Failed extends ConsumerWidget {
  const new({required this.scope, required this.failure});

  final LibraryScope scope;
  final DocumentFailure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return BrickEmptyState(
      icon: Icons.error_outline,
      title: l10n.documentFailure(failure),
      action: BrickButton(
        label: l10n.libraryTryAgain,
        variant: BrickButtonVariant.secondary,
        onPressed: () => ref.invalidate(folderDocumentsControllerProvider),
      ),
    );
  }
}
