sealed class TextFailure {
  const new();
}

final class TextCancelled extends TextFailure {
  const new();
}

final class TextBusy extends TextFailure {
  const new();
}

final class TextDocumentMissing extends TextFailure {
  const new();
}

final class TextUnsupportedLanguage extends TextFailure {
  const new();
}

final class TextNotRead extends TextFailure {
  const new();
}

final class TextMoreThanOnePage extends TextFailure {
  const new();
}

final class TextContactEmpty extends TextFailure {
  const new();
}

final class TextNotWritten extends TextFailure {
  const new();
}

final class TextUnexpected extends TextFailure {
  const new(this.code);

  final String code;
}
