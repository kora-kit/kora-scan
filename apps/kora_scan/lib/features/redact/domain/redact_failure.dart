sealed class RedactFailure {
  const new();
}

final class RedactCancelled extends RedactFailure {
  const new();
}

final class RedactNothingBoxed extends RedactFailure {
  const new();
}

final class RedactBoxOutOfPage extends RedactFailure {
  const new();
}

final class RedactBoxTooSmall extends RedactFailure {
  const new();
}

final class RedactDocumentMissing extends RedactFailure {
  const new();
}

final class RedactPageUnreadable extends RedactFailure {
  const new();
}

final class RedactUnexpected extends RedactFailure {
  const new(this.code);

  final String code;
}
