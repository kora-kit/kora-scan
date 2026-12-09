import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/combine/data/bridge_combine_repository.dart';
import 'package:brick_scan/features/combine/domain/combine_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'combine_providers.g.dart';

@Riverpod(keepAlive: true)
CombineRepository combineRepository(Ref ref) =>
    BridgeCombineRepository(() => ref.read(scanEngineProvider.future));
