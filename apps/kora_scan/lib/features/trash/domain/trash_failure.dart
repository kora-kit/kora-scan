sealed class TrashFailure {
  const new();
}

final class TrashNotFound extends TrashFailure {
  const new();
}

final class TrashUnexpected extends TrashFailure {
  const new(this.code);

  final String code;
}
