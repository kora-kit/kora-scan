abstract interface class PhotoSaver {
  Future<bool> allowed();

  Future<bool> request();

  Future<bool> save(String path, {required String title});
}
