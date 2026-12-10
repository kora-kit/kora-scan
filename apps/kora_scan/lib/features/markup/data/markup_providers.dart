import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/markup/data/bridge_markup_repository.dart';
import 'package:kora_scan/features/markup/domain/markup_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'markup_providers.g.dart';

@Riverpod(keepAlive: true)
MarkupRepository markupRepository(Ref ref) =>
    BridgeMarkupRepository(() => ref.read(scanEngineProvider.future));
