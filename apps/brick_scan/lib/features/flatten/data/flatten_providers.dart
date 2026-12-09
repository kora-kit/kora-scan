import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/flatten/data/bridge_flatten_repository.dart';
import 'package:brick_scan/features/flatten/domain/flatten_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'flatten_providers.g.dart';

@Riverpod(keepAlive: true)
FlattenRepository flattenRepository(Ref ref) =>
    BridgeFlattenRepository(() => ref.read(scanEngineProvider.future));
