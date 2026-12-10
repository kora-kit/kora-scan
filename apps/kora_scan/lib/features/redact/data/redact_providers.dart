import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/redact/data/bridge_redact_repository.dart';
import 'package:kora_scan/features/redact/domain/redact_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'redact_providers.g.dart';

@Riverpod(keepAlive: true)
RedactRepository redactRepository(Ref ref) =>
    BridgeRedactRepository(() => ref.read(scanEngineProvider.future));
