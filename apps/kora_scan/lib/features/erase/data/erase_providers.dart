import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/erase/data/bridge_erase_repository.dart';
import 'package:kora_scan/features/erase/domain/erase_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'erase_providers.g.dart';

@Riverpod(keepAlive: true)
EraseRepository eraseRepository(Ref ref) =>
    BridgeEraseRepository(() => ref.read(scanEngineProvider.future));
