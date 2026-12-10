sealed class EraseFailure {
  const new();
}

final class ErasePageMissing extends EraseFailure {
  const new();
}

final class ErasePageUnreadable extends EraseFailure {
  const new();
}

final class EraseNotScanned extends EraseFailure {
  const new();
}

final class EraseTooLarge extends EraseFailure {
  const new();
}

final class EraseInvalid extends EraseFailure {
  const new();
}

final class EraseUnexpected extends EraseFailure {
  const new(this.code);

  final String code;
}
