import 'package:brick_scan/features/unlock/data/unlock_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class UnlockGate extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LifetimeUnlockGate(
      store: ref.watch(lifetimeUnlockStoreProvider),
      unlocked: (_) => child,
      locked: (_, state) => _UnlockOffer(state: state),
    );
  }
}

class _UnlockOffer extends ConsumerStatefulWidget {
  const new({required this.state});

  final LifetimeUnlockState state;

  @override
  ConsumerState<_UnlockOffer> createState() => _UnlockOfferState();
}

class _UnlockOfferState extends ConsumerState<_UnlockOffer> {
  LifetimeUnlockFailure? _failure;

  Future<void> _run(
    Future<LifetimeUnlockState> Function(LifetimeUnlockStore) action,
  ) async {
    final outcome = await action(ref.read(lifetimeUnlockStoreProvider));
    if (!mounted) return;
    setState(() {
      _failure = switch (outcome) {
        LifetimeUnlockFailed(:final reason) => reason,
        _ => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    return BrickUnlockPanel(
      headline: l10n.unlockHeadline,
      benefits: [l10n.unlockBenefitCombine, l10n.unlockBenefitOnce],
      buyLabel: l10n.unlockBuy,
      restoreLabel: l10n.unlockRestore,
      busy: widget.state is LifetimePending,
      notice: failure == null ? null : l10n.unlockFailure(failure),
      onBuy: () => _run((store) => store.purchase()),
      onRestore: () => _run((store) => store.restore()),
    );
  }
}

extension UnlockFailureText on AppLocalizations {
  String unlockFailure(LifetimeUnlockFailure failure) => switch (failure) {
    LifetimeUnlockFailure.cancelled => unlockCancelled,
    LifetimeUnlockFailure.storeUnavailable => unlockStoreUnavailable,
    LifetimeUnlockFailure.notFound => unlockNotFound,
    LifetimeUnlockFailure.unknown => unlockUnknown,
  };
}
