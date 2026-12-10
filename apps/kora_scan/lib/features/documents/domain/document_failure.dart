sealed class DocumentFailure {
  const new();
}

final class DocumentNotFound extends DocumentFailure {
  const new();
}

final class DocumentFolderNotFound extends DocumentFailure {
  const new();
}

final class DocumentPageNotFound extends DocumentFailure {
  const new();
}

final class DocumentInvalidTitle extends DocumentFailure {
  const new();
}

final class DocumentImageUnreadable extends DocumentFailure {
  const new();
}

final class DocumentImageTooLarge extends DocumentFailure {
  const new();
}

final class DocumentTooManyPages extends DocumentFailure {
  const new();
}

final class DocumentInvalidCorners extends DocumentFailure {
  const new();
}

final class DocumentLastPage extends DocumentFailure {
  const new();
}

final class DocumentPdfPageFixed extends DocumentFailure {
  const new();
}

final class DocumentTrimTooSmall extends DocumentFailure {
  const new();
}

final class DocumentInvalidTrim extends DocumentFailure {
  const new();
}

final class DocumentUnexpected extends DocumentFailure {
  const new(this.code);

  final String code;
}
