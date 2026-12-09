import 'dart:async';

import 'package:brick_scan/app/accent.dart';
import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/app/incoming_gate.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/lock/presentation/lock_gate.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class BrickScanApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BrickScanApp> createState() => _BrickScanAppState();
}

class _BrickScanAppState extends ConsumerState<BrickScanApp> {
  @override
  void initState() {
    super.initState();
    unawaited(_resumeTextOnceShown());
  }

  Future<void> _resumeTextOnceShown() async {
    try {
      await ref.read(scanEngineProvider.future);
    } on Exception {
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await ref.read(textQueueProvider.notifier).resumePending();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: BrickTheme.light(accent: scanAccent),
      darkTheme: BrickTheme.dark(accent: scanAccent),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => LockGate(
        child: IncomingGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
