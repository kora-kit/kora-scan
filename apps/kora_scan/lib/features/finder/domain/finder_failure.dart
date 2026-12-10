sealed class FinderFailure {
  const new();
}

final class FinderPhotoUnreadable extends FinderFailure {
  const new();
}

final class FinderUnexpected extends FinderFailure {
  const new(this.code);

  final String code;
}
