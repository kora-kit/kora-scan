sealed class ExportFailure {
  const new();
}

final class ExportCancelled extends ExportFailure {
  const new();
}

final class ExportBusy extends ExportFailure {
  const new();
}

final class ExportDocumentMissing extends ExportFailure {
  const new();
}

final class ExportPageUnreadable extends ExportFailure {
  const new();
}

final class ExportNotWritten extends ExportFailure {
  const new();
}

final class ExportTargetTooSmall extends ExportFailure {
  const new();
}

final class ExportBadPassword extends ExportFailure {
  const new();
}

final class ExportWatermarkText extends ExportFailure {
  const new();
}

final class ExportUnexpected extends ExportFailure {
  const new(this.code);

  final String code;
}
