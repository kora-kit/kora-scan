import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/combine/data/bridge_combine_repository.dart';
import 'package:kora_scan/features/combine/domain/combine_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'combine_providers.g.dart';

@Riverpod(keepAlive: true)
CombineRepository combineRepository(Ref ref) =>
    BridgeCombineRepository(() => ref.read(scanEngineProvider.future));
