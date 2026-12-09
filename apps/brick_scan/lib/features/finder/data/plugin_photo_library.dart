import 'dart:typed_data';

import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_scan/features/finder/domain/photo_library.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _reducedSide = 512;
const _reducedQuality = 80;

class PluginPhotoLibrary implements PhotoLibrary {
  const new();

  static const _ask = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.image,
      mediaLocation: false,
    ),
  );

  static PhotoAccess _from(PermissionState state) => switch (state) {
    PermissionState.authorized => PhotoAccess.full,
    PermissionState.limited => PhotoAccess.limited,
    _ => PhotoAccess.denied,
  };

  static FilterOptionGroup _filter(DateTime? since) => FilterOptionGroup(
    createTimeCond: since == null
        ? null
        : DateTimeCond(min: since, max: DateTime.utc(9999)),
    orders: const [OrderOption()],
  );

  @override
  Future<PhotoAccess> access() async =>
      _from(await PhotoManager.getPermissionState(requestOption: _ask));

  @override
  Future<PhotoAccess> request() async =>
      _from(await PhotoManager.requestPermissionExtend(requestOption: _ask));

  @override
  Future<int> count(DateTime? since) => PhotoManager.getAssetCount(
    filterOption: _filter(since),
    type: RequestType.image,
  );

  @override
  Future<List<LibraryPhoto>> page(DateTime? since, int start, int count) async {
    if (count <= 0) return const [];
    final assets = await PhotoManager.getAssetListRange(
      start: start,
      end: start + count,
      filterOption: _filter(since),
      type: RequestType.image,
    );
    return [
      for (final asset in assets)
        LibraryPhoto(id: asset.id, takenAt: asset.createDateTime),
    ];
  }

  @override
  Future<Uint8List?> reduced(String id) async {
    final asset = await AssetEntity.fromId(id);
    if (asset == null || !await asset.isLocallyAvailable()) return null;
    return await asset.thumbnailDataWithOption(
      const ThumbnailOption(
        size: ThumbnailSize.square(_reducedSide),
        quality: _reducedQuality,
      ),
    );
  }

  @override
  Future<String?> original(String id) async {
    final asset = await AssetEntity.fromId(id);
    if (asset == null || !await asset.isLocallyAvailable(isOrigin: true)) {
      return null;
    }
    return (await asset.originFile)?.path;
  }

  @override
  Future<void> changeSelection() => PhotoManager.presentLimited();

  @override
  Future<void> openSettings() => PhotoManager.openSetting();
}

class PreferencesFinderIntroStore implements FinderIntroStore {
  const new();

  static const _key = 'scan.finder_intro_seen';

  @override
  Future<bool> seen() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  @override
  Future<void> markSeen() async {
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  }
}
