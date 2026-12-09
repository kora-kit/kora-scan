import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/redact/data/bridge_redact_repository.dart';
import 'package:brick_scan/features/redact/domain/redact_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'redact_providers.g.dart';

@Riverpod(keepAlive: true)
RedactRepository redactRepository(Ref ref) =>
    BridgeRedactRepository(() => ref.read(scanEngineProvider.future));
