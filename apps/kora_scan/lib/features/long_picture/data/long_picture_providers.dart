import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/long_picture/data/bridge_long_picture_repository.dart';
import 'package:kora_scan/features/long_picture/domain/long_picture_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'long_picture_providers.g.dart';

@Riverpod(keepAlive: true)
LongPictureRepository longPictureRepository(Ref ref) =>
    BridgeLongPictureRepository(() => ref.read(scanEngineProvider.future));
