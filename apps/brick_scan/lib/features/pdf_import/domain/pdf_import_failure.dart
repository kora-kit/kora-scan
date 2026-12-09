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

final class PdfUnexpected extends PdfImportFailure {
  const new(this.code);

  final String code;
}
