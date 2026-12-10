import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/vault/domain/vault_failure.dart';
import 'package:kora_scan/features/vault/presentation/vault_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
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
    return KoraScaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Semantics(
            liveRegion: true,
            child: KoraEmptyState(
              icon: Icons.lock_clock_outlined,
              title: l10n.libraryCannotOpenTitle,
              message: reason,
              action: retry
                  ? KoraButton(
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
