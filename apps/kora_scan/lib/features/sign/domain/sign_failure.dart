sealed class SignFailure {
  const new();
}

final class SignCancelled extends SignFailure {
  const new();
}

final class SignEmptyDrawing extends SignFailure {
  const new();
}

final class SignSignatureMissing extends SignFailure {
  const new();
}

final class SignOutOfBounds extends SignFailure {
  const new();
}

final class SignTextTooLong extends SignFailure {
  const new();
}

final class SignTextUnsupported extends SignFailure {
  const new();
}

final class SignDocumentMissing extends SignFailure {
  const new();
}

final class SignPageUnreadable extends SignFailure {
  const new();
}

final class SignNoInk extends SignFailure {
  const new();
}

final class SignPhotoUnreadable extends SignFailure {
  const new();
}

final class SignPhotoTooLarge extends SignFailure {
  const new();
}

final class SignUnexpected extends SignFailure {
  const new(this.code);

  final String code;
}
