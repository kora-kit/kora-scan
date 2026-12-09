import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/folder_actions.dart';
import 'package:brick_scan/features/vault/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class VaultScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final folders = ref.watch(vaultControllerProvider);
    final state = _loadState(folders);
    return BrickScaffold(
      title: l10n.vaultTitle,
      banner: const _UnfinishedScan(),
      actions: [
        BrickButton(
          label: l10n.vaultUnfiled,
          variant: BrickButtonVariant.quiet,
          onPressed: () => context.push(
            AppRoutes.folderLocation(id: null, name: l10n.vaultUnfiled),
          ),
        ),
        BrickButton(
          label: l10n.trashOpen,
          variant: BrickButtonVariant.quiet,
          onPressed: () => context.push(AppRoutes.recentlyDeleted),
        ),
        BrickButton(
          label: l10n.settingsOpen,
          variant: BrickButtonVariant.quiet,
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ],
      primaryAction: BrickButton(
        label: l10n.vaultNewFolder,
        icon: Icons.create_new_folder_outlined,
        expand: true,
        onPressed: () => FolderNameSheet.showCreate(context),
      ),
      body: BrickAsyncView<List<ScanFolder>>(
        state: state,
        isEmpty: (value) => value.isEmpty,
        data: (_, value) => _FolderList(folders: value),
        empty: (_) => BrickEmptyState(
          icon: Icons.folder_off_outlined,
          title: l10n.vaultEmptyTitle,
          message: l10n.vaultEmptyMessage,
        ),
        error: (_, failure) => _VaultError(failure: failure),
      ),
    );
  }
}

class _FolderList extends StatelessWidget {
  const new({required this.folders});

  final List<ScanFolder> folders;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: folders.length,
      itemBuilder: (context, index) => BrickListItem(
        key: ValueKey(folders[index].id),
        icon: Icons.folder_outlined,
        title: folders[index].name,
        onTap: () => showFolderActions(context, folders[index]),
      ),
    );
  }
}

class _VaultError extends ConsumerWidget {
  const new({required this.failure});

  final Object failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    return BrickEmptyState(
      icon: Icons.error_outline,
      title: l10n.vaultFailure(
        failure is VaultFailure ? failure : const VaultUnexpected('app'),
      ),
      action: BrickButton(
        label: l10n.vaultRetry,
        variant: BrickButtonVariant.secondary,
        onPressed: () => ref.read(vaultControllerProvider.notifier).reload(),
      ),
    );
  }
}

BrickLoadState<List<ScanFolder>> _loadState(
  AsyncValue<Result<List<ScanFolder>, VaultFailure>> folders,
) {
  return switch (folders) {
    AsyncData(value: Ok(:final value)) => BrickLoaded(value),
    AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
    AsyncError() => const BrickLoadFailed(VaultUnexpected('app.unexpected')),
    AsyncLoading() => const BrickLoading(),
  };
}

class _UnfinishedScan extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = ref.watch(pendingCaptureCountProvider).value ?? 0;
    if (count == 0) return const SizedBox.shrink();
    return BrickStatusBanner(
      message: l10n.captureUnfinished(count),
      icon: Icons.document_scanner_outlined,
      action: BrickButton(
        label: l10n.captureReview,
        variant: BrickButtonVariant.quiet,
        onPressed: () => context.push(AppRoutes.captureLocation(null)),
      ),
    );
  }
}
