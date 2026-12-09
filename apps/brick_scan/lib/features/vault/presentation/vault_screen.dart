import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/features/vault/presentation/vault_overview.dart';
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
      largeTitle: true,
      actions: [
        BrickButton(
          label: l10n.searchOpen,
          icon: Icons.search,
          variant: BrickButtonVariant.quiet,
          onPressed: () => context.push(AppRoutes.searchLocation(null)),
        ),
      ],
      banner: const _UnfinishedScan(),
      floatingAction: BrickFab(
        icon: Icons.create_new_folder_outlined,
        label: l10n.vaultNewFolder,
        extended: true,
        onPressed: () => FolderNameSheet.showCreate(context),
      ),
      body: BrickAsyncView<List<ScanFolder>>(
        state: state,
        isEmpty: (_) => false,
        data: (_, value) => VaultOverview(folders: value),
        empty: (_) => const VaultOverview(folders: []),
        error: (_, failure) => _VaultError(failure: failure),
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
