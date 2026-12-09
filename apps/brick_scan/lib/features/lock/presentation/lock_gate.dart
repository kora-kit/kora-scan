import 'dart:async';

import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/lock/data/lock_providers.dart';
import 'package:brick_scan/features/lock/presentation/lock_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LockGate extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final title = AppLocalizations.of(context).captureScan;
    unawaited(ref.read(lockControllerProvider.notifier).load());
    unawaited(
      ref
          .read(scanShortcutProvider)
          .offer(
            title,
            () => ref
                .read(appRouterProvider)
                .push(AppRoutes.captureLocation(null)),
          ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(lockControllerProvider.notifier);
    switch (state) {
      case AppLifecycleState.resumed:
        controller.returned();
      case AppLifecycleState.inactive:
        controller.left(away: false);
      case AppLifecycleState.hidden ||
          AppLifecycleState.paused ||
          AppLifecycleState.detached:
        controller.left(away: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(lockControllerProvider);
    final asks = lock.ready && !lock.covered && lock.on && lock.locked;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: lock.hidesContent,
          child: TickerMode(enabled: !lock.hidesContent, child: widget.child),
        ),
        if (asks)
          const _LockScreen()
        else if (lock.hidesContent)
          ColoredBox(color: context.brick.colors.surface),
      ],
    );
  }
}

class _LockScreen extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<_LockScreen> {
  bool _refused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final reason = AppLocalizations.of(context).lockReason;
    final passed = await ref
        .read(lockControllerProvider.notifier)
        .unlock(reason);
    if (mounted && !passed) setState(() => _refused = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: context.brick.colors.surface,
      child: SafeArea(
        child: BrickEmptyState(
          icon: Icons.lock_outline,
          title: l10n.lockTitle,
          message: _refused ? l10n.lockRefused : l10n.lockMessage,
          action: BrickButton(
            label: l10n.lockUnlock,
            icon: Icons.lock_open_outlined,
            onPressed: _unlock,
          ),
        ),
      ),
    );
  }
}
