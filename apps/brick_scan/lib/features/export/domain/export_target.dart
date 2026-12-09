abstract interface class ExportTarget {
  Future<String> reserve(String fileName);

  Future<void> share(String path, {required String mimeType});

  Future<void> release(String path);
}
