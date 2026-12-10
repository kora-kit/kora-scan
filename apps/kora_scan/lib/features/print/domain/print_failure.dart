sealed class PrintFailure {
  const new();
}

final class PrintCancelled extends PrintFailure {
  const new();
}

final class PrintDocumentMissing extends PrintFailure {
  const new();
}

final class PrintPageUnreadable extends PrintFailure {
  const new();
}

final class PrintNotPrepared extends PrintFailure {
  const new();
}

final class PrintUnavailable extends PrintFailure {
  const new();
}

final class PrintUnexpected extends PrintFailure {
  const new(this.code);

  final String code;
}
