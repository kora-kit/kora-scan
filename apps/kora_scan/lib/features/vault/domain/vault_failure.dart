sealed class VaultFailure {
  const new();
}

final class VaultInvalidName extends VaultFailure {
  const new();
}

final class VaultLocked extends VaultFailure {
  const new();
}

final class VaultNewerData extends VaultFailure {
  const new();
}

final class VaultUnexpected extends VaultFailure {
  const new(this.code);

  final String code;
}

final class VaultFolderNotFound extends VaultFailure {
  const new();
}

final class VaultNameTaken extends VaultFailure {
  const new();
}

final class VaultTooDeep extends VaultFailure {
  const new();
}

final class VaultIntoItself extends VaultFailure {
  const new();
}
