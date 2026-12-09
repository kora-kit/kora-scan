import 'package:brick_ui/brick_ui.dart';

class StoreUnavailableUnlockStore implements LifetimeUnlockStore {
  const new();

  static const _unavailable = LifetimeUnlockFailed(
    LifetimeUnlockFailure.storeUnavailable,
  );

  @override
  LifetimeUnlockState get current => const LifetimeLocked();

  @override
  Stream<LifetimeUnlockState> watch() => Stream.value(current);

  @override
  Future<LifetimeUnlockProduct?> product() async => null;

  @override
  Future<LifetimeUnlockState> purchase() async => _unavailable;

  @override
  Future<LifetimeUnlockState> restore() async => _unavailable;
}
