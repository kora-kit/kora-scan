import 'package:brick_scan/features/photo_save/domain/photo_saver.dart';
import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

class PluginPhotoSaver implements PhotoSaver {
  const new();

  static const _ask = PermissionRequestOption(
    iosAccessLevel: IosAccessLevel.addOnly,
    androidPermission: AndroidPermission(
      type: RequestType.image,
      mediaLocation: false,
    ),
  );

  static bool _may(PermissionState state) =>
      state == PermissionState.authorized || state == PermissionState.limited;

  @override
  Future<bool> allowed() async =>
      _may(await PhotoManager.getPermissionState(requestOption: _ask));

  @override
  Future<bool> request() async =>
      _may(await PhotoManager.requestPermissionExtend(requestOption: _ask));

  @override
  Future<bool> save(String path, {required String title}) async {
    try {
      await PhotoManager.editor.saveImageWithPath(path, title: title);
      return true;
    } on PlatformException {
      return false;
    }
  }
}
