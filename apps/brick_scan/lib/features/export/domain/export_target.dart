abstract interface class ExportTarget {
  Future<String> reserveFolder();

  Future<void> share(List<String> paths, {required String mimeType});

  Future<void> release(String folder);
}
