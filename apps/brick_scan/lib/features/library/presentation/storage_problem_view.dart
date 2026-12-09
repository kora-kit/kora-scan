import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class StorageProblemView extends ConsumerWidget {
  const new({required this.failure, super.key});

  final VaultFailure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (reason, retry) = switch (failure) {
      VaultLocked() => (l10n.libraryCannotOpenKey, true),
      VaultNewerData() => (l10n.libraryCannotOpenNewer, false),
      VaultInvalidName() ||
      VaultNameTaken() ||
      VaultTooDeep() ||
      VaultIntoItself() ||
      VaultFolderNotFound() ||
      VaultUnexpected() => (l10n.libraryCannotOpenDamaged, true),
    };
    return BrickScaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Semantics(
            liveRegion: true,
            child: BrickEmptyState(
              icon: Icons.lock_clock_outlined,
              title: l10n.libraryCannotOpenTitle,
              message: reason,
              action: retry
                  ? BrickButton(
                      label: l10n.libraryTryAgain,
                      icon: Icons.refresh_rounded,
                      onPressed: () =>
                          ref.read(vaultControllerProvider.notifier).reload(),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
