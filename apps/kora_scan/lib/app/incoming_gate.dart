import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/incoming_import.dart';
import 'package:kora_scan/app/incoming_text.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/documents/presentation/default_title.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class IncomingGate extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<IncomingGate> createState() => _IncomingGateState();
}

class _IncomingGateState extends ConsumerState<IncomingGate> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context);
    ref
        .read(incomingImportProvider.notifier)
        .start(
          titleFor: l10n.defaultTitle,
          untitledPdf: l10n.pdfImportUntitled,
        );
  }

  void _show(IncomingResult result) {
    final router = ref.read(appRouterProvider);
    final ids = result.documentIds;
    final picture = result.pictureDocumentId;
    if (picture != null && ids.length == 1) {
      unawaited(router.push(AppRoutes.reviewLocation(picture, fresh: true)));
    } else if (ids.isNotEmpty) {
      unawaited(router.push(AppRoutes.saveScansLocation(ids)));
    }
    final failure = result.failure;
    if (failure == null) return;
    Route<Object?>? top;
    router.routerDelegate.navigatorKey.currentState?.popUntil((route) {
      top = route;
      return true;
    });
    final shown = top;
    final below = shown is ModalRoute<Object?> ? shown.subtreeContext : null;
    if (below == null) return;
    KoraToast.show(
      below,
      message: AppLocalizations.of(context).incomingFailure(failure),
      tone: KoraTone.danger,
      icon: Icons.error_outline,
      live: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(incomingImportProvider, (_, result) {
      if (result != null) _show(result);
    });
    return widget.child;
  }
}
