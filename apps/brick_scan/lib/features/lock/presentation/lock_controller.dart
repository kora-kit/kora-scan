import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/features/lock/data/lock_providers.dart';
import 'package:brick_scan/features/lock/domain/app_lock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lock_controller.freezed.dart';
part 'lock_controller.g.dart';

@freezed
abstract class LockState with _$LockState {
  const factory({
    @Default(false) bool ready,
    @Default(false) bool on,
    @Default(LockDelay.atOnce) LockDelay delay,
    @Default(true) bool locked,
    @Default(false) bool covered,
    @Default(false) bool available,
  }) = _LockState;

  const new _();

  bool get hidesContent => !ready || covered || (on && locked);
}

@Riverpod(keepAlive: true)
class LockController extends _$LockController {
  DateTime? _leftAt;
  bool _asking = false;

  @override
  LockState build() => const LockState();

  Future<void> load() async {
    try {
      final choice = await ref.read(lockStoreProvider).read();
      final available = await ref.read(deviceAuthProvider).available();
      final on = choice.on && available;
      state = LockState(
        ready: true,
        on: on,
        delay: choice.delay,
        locked: on,
        available: available,
      );
      await ref.read(screenShieldProvider).setHidden(hidden: on);
    } on Exception {
      state = const LockState(ready: true, locked: false);
    }
  }

  Future<bool> unlock(String reason) async {
    if (!state.on || !state.locked) return true;
    final passed = await _ask(reason);
    if (passed) state = state.copyWith(locked: false, covered: false);
    return passed;
  }

  Future<bool> setOn(String reason, {required bool on}) async {
    if (!state.available || !await _ask(reason)) return false;
    await ref.read(lockStoreProvider).write((on: on, delay: state.delay));
    await ref.read(screenShieldProvider).setHidden(hidden: on);
    state = state.copyWith(on: on, locked: false);
    return true;
  }

  Future<void> setDelay(LockDelay delay) async {
    await ref.read(lockStoreProvider).write((on: state.on, delay: delay));
    state = state.copyWith(delay: delay);
  }

  void left({required bool away}) {
    if (!state.on || _asking) return;
    if (away) _leftAt ??= ref.read(clockProvider)();
    state = state.copyWith(covered: true);
  }

  void returned() {
    if (!state.on || _asking) return;
    final leftAt = _leftAt;
    _leftAt = null;
    final away = leftAt == null
        ? Duration.zero
        : ref.read(clockProvider)().difference(leftAt);
    state = state.copyWith(
      covered: false,
      locked: state.locked || (leftAt != null && away >= state.delay.wait),
    );
  }

  Future<bool> _ask(String reason) async {
    if (_asking) return false;
    _asking = true;
    try {
      return await ref.read(deviceAuthProvider).authenticate(reason);
    } finally {
      _asking = false;
      _leftAt = null;
    }
  }
}
