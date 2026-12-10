sealed class ArchiveFailure {
  const new();
}

final class ArchiveCancelled extends ArchiveFailure {
  const new();
}

final class ArchiveNotRecognised extends ArchiveFailure {
  const new();
}

final class ArchiveNewerVersion extends ArchiveFailure {
  const new();
}

final class ArchiveDamaged extends ArchiveFailure {
  const new();
}

final class ArchiveNotWritten extends ArchiveFailure {
  const new();
}

final class ArchiveFolderMissing extends ArchiveFailure {
  const new();
}

final class ArchiveUnexpected extends ArchiveFailure {
  const new(this.code);

  final String code;
}
