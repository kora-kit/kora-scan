sealed class LibraryFailure {
  const new();
}

final class LibraryDocumentMissing extends LibraryFailure {
  const new();
}

final class LibraryFolderMissing extends LibraryFailure {
  const new();
}

final class LibraryUnexpected extends LibraryFailure {
  const new(this.code);

  final String code;
}
