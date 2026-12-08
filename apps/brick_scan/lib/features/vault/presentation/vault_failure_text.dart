import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension VaultFailureText on AppLocalizations {
  String vaultFailure(VaultFailure failure) => switch (failure) {
    VaultInvalidName() => vaultFailureInvalidName,
    VaultLocked() => vaultFailureLocked,
    VaultNewerData() => vaultFailureNewerData,
    VaultFolderNotFound() => vaultFailureFolderNotFound,
    VaultUnexpected(:final code) => vaultFailureUnexpected(code),
  };
}
