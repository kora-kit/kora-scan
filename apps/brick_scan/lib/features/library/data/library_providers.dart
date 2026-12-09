import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/library/data/bridge_library_repository.dart';
import 'package:brick_scan/features/library/data/stored_library_preferences.dart';
import 'package:brick_scan/features/library/domain/library_preferences.dart';
import 'package:brick_scan/features/library/domain/library_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_providers.g.dart';

@Riverpod(keepAlive: true)
LibraryRepository libraryRepository(Ref ref) =>
    BridgeLibraryRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
LibraryPreferences libraryPreferences(Ref ref) =>
    const StoredLibraryPreferences();
