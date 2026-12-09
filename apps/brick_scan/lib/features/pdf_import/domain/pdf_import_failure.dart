sealed class PdfImportFailure {
  const new();
}

final class PdfNotSupported extends PdfImportFailure {
  const new();
}

final class PdfDamaged extends PdfImportFailure {
  const new();
}

final class PdfProtected extends PdfImportFailure {
  const new();
}

final class PdfTooLarge extends PdfImportFailure {
  const new();
}

final class PdfTooManyPages extends PdfImportFailure {
  const new();
}

final class PdfFolderMissing extends PdfImportFailure {
  const new();
}

final class TextFileTooLarge extends PdfImportFailure {
  const new();
}

final class TextFileNotText extends PdfImportFailure {
  const new();
}

final class TextFileEmpty extends PdfImportFailure {
  const new();
}

final class TextFileCharacters extends PdfImportFailure {
  const new();
}

final class TextFileTooLong extends PdfImportFailure {
  const new();
}

final class TextFileTable extends PdfImportFailure {
  const new();
}

final class PdfUnexpected extends PdfImportFailure {
  const new(this.code);

  final String code;
}
