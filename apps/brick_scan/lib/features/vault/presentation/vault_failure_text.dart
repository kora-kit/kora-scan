import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension VaultFailureText on AppLocalizations {
  String vaultFailure(VaultFailure failure) => switch (failure) {
    VaultInvalidName() => vaultFailureInvalidName,
    VaultLocked() => vaultFailureLocked,
    VaultNewerData() => vaultFailureNewerData,
    VaultFolderNotFound() => vaultFailureFolderNotFound,
    VaultNameTaken() => vaultFailureNameTaken,
    VaultTooDeep() => vaultFailureTooDeep(maxFolderDepth),
    VaultIntoItself() => vaultFailureIntoItself,
    VaultUnexpected(:final code) => vaultFailureUnexpected(code),
  };
}
