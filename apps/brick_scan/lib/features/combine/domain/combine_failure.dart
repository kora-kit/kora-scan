sealed class CombineFailure {
  const new();
}

final class CombineNeedsUnlock extends CombineFailure {
  const new();
}

final class CombineCancelled extends CombineFailure {
  const new();
}

final class CombineDocumentMissing extends CombineFailure {
  const new();
}

final class CombinePageUnreadable extends CombineFailure {
  const new();
}

final class CombineTooManyPages extends CombineFailure {
  const new();
}

final class CombineInvalidRange extends CombineFailure {
  const new();
}

final class CombineInvalidTitle extends CombineFailure {
  const new();
}

final class CombineUnexpected extends CombineFailure {
  const new(this.code);

  final String code;
}
