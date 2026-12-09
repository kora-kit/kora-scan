import 'package:brick_scan/features/photo_save/domain/photo_saver.dart';

class MemoryPhotoSaver implements PhotoSaver {
  new({this.granted = false, this.grants = true, this.writes = true});

  bool granted;
  bool grants;
  bool writes;
  int requests = 0;
  final saved = <String>[];

  @override
  Future<bool> allowed() async => granted;

  @override
  Future<bool> request() async {
    requests++;
    return granted = granted || grants;
  }

  @override
  Future<bool> save(String path, {required String title}) async {
    if (!granted || !writes) return false;
    saved.add(path);
    return true;
  }
}
