sealed class MarkupFailure {
  const new();
}

final class MarkupPageMissing extends MarkupFailure {
  const new();
}

final class MarkupPageUnreadable extends MarkupFailure {
  const new();
}

final class MarkupGone extends MarkupFailure {
  const new();
}

final class MarkupTooMany extends MarkupFailure {
  const new();
}

final class MarkupNoteTooLong extends MarkupFailure {
  const new();
}

final class MarkupNoteEmpty extends MarkupFailure {
  const new();
}

final class MarkupInvalid extends MarkupFailure {
  const new();
}

final class MarkupUnexpected extends MarkupFailure {
  const new(this.code);

  final String code;
}
