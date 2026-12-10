import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/trash/data/bridge_trash_repository.dart';
import 'package:kora_scan/features/trash/domain/trash_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'trash_providers.g.dart';

@Riverpod(keepAlive: true)
TrashRepository trashRepository(Ref ref) =>
    BridgeTrashRepository(() => ref.read(scanEngineProvider.future));
