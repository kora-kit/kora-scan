import 'package:brick_scan/features/unlock/data/store_unavailable_unlock_store.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'unlock_providers.g.dart';

@Riverpod(keepAlive: true)
LifetimeUnlockStore lifetimeUnlockStore(Ref ref) =>
    const StoreUnavailableUnlockStore();
