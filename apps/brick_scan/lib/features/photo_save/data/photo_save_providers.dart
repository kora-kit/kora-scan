import 'package:brick_scan/features/photo_save/data/plugin_photo_saver.dart';
import 'package:brick_scan/features/photo_save/domain/photo_saver.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_save_providers.g.dart';

@Riverpod(keepAlive: true)
PhotoSaver photoSaver(Ref ref) => const PluginPhotoSaver();
