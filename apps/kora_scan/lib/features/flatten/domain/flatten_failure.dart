sealed class FlattenFailure {
  const new();
}

final class FlattenPageMissing extends FlattenFailure {
  const new();
}

final class FlattenDocumentMissing extends FlattenFailure {
  const new();
}

final class FlattenPageUnreadable extends FlattenFailure {
  const new();
}

final class FlattenNotScanned extends FlattenFailure {
  const new();
}

final class FlattenNothingToGoBy extends FlattenFailure {
  const new();
}

final class FlattenUnexpected extends FlattenFailure {
  const new(this.code);

  final String code;
}
