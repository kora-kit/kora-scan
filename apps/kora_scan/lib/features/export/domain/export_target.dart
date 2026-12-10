import 'dart:typed_data';

sealed class SaveOutcome {
  const new();
}

final class SavedFiles extends SaveOutcome {
  const new(this.bytes);

  final int bytes;
}

final class SaveDismissed extends SaveOutcome {
  const new();
}

final class SaveRefused extends SaveOutcome {
  const new();
}

enum ShareOutcome { sent, dismissed }

abstract interface class ExportTarget {
  Future<String> reserveFolder();

  Future<ShareOutcome> share(List<String> paths, {required String mimeType});

  Future<SaveOutcome> save(List<String> paths, {required String mimeType});

  Future<Uint8List> read(String path);

  Future<void> release(String folder);
}
