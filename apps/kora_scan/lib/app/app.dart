import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/accent.dart';
import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/app/incoming_gate.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/lock/presentation/lock_gate.dart';
import 'package:kora_scan/features/text/presentation/text_queue.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class KoraScanApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<KoraScanApp> createState() => _KoraScanAppState();
}

class _KoraScanAppState extends ConsumerState<KoraScanApp> {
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
      theme: KoraTheme.light(accent: scanAccent),
      darkTheme: KoraTheme.dark(accent: scanAccent),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => LockGate(
        child: IncomingGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
