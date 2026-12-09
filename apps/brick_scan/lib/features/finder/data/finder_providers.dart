import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/finder/data/bridge_finder_repository.dart';
import 'package:brick_scan/features/finder/data/plugin_photo_library.dart';
import 'package:brick_scan/features/finder/domain/finder_repository.dart';
import 'package:brick_scan/features/finder/domain/photo_library.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'finder_providers.g.dart';

@Riverpod(keepAlive: true)
FinderRepository finderRepository(Ref ref) =>
    BridgeFinderRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
PhotoLibrary photoLibrary(Ref ref) => const PluginPhotoLibrary();

@Riverpod(keepAlive: true)
FinderIntroStore finderIntroStore(Ref ref) =>
    const PreferencesFinderIntroStore();
