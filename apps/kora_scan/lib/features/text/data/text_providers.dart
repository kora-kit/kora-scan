import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/text/data/bridge_text_repository.dart';
import 'package:kora_scan/features/text/domain/text_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'text_providers.g.dart';

@Riverpod(keepAlive: true)
TextRepository textRepository(Ref ref) =>
    BridgeTextRepository(() => ref.read(scanEngineProvider.future));
