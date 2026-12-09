import 'package:brick_scan/features/editing/presentation/discard_sheet.dart';
import 'package:brick_scan/features/erase/domain/erase_failure.dart';
import 'package:brick_scan/features/erase/presentation/erase_canvas.dart';
import 'package:brick_scan/features/erase/presentation/erase_controller.dart';
import 'package:brick_scan/features/erase/presentation/erase_text.dart';
import 'package:brick_scan/features/erase/presentation/erase_toolbar.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EraseScreen extends ConsumerWidget {
  const new({required this.pageId, super.key});

  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = eraseControllerProvider(pageId);
    ref.listen(provider, (previous, next) {
      if (next.saved && !(previous?.saved ?? false)) {
        Navigator.of(context).maybePop();
      }
    });
    final erase = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final page = erase.page;
    final failure = erase.failure;
    return PopScope(
      canPop: !erase.canUndo || erase.saved,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        final choice = await DiscardSheet.showTool(context, canSave: true);
        if (!context.mounted) return;
        switch (choice) {
          case DiscardChoice.keepEditing:
            return;
          case DiscardChoice.discard:
            Navigator.of(context).pop();
          case DiscardChoice.save:
            await controller.keep();
        }
      },
      child: BrickScaffold(
        title: l10n.eraseTitle,
        primaryAction: page == null
            ? null
            : BrickButton(
                label: erase.applied ? l10n.eraseKeep : l10n.eraseApply,
                icon: erase.applied
                    ? Icons.check
                    : Icons.auto_fix_high_outlined,
                expand: true,
                loading: erase.working,
                onPressed: erase.working
                    ? null
                    : erase.applied
                    ? controller.keep
                    : controller.apply,
              ),
        body: !erase.ready
            ? Center(child: BrickProgress(label: l10n.eraseLoading))
            : page == null
            ? BrickEmptyState(
                icon: Icons.error_outline,
                title: l10n.eraseFailure(
                  failure ?? const ErasePageUnreadable(),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BrickStatusBanner(
                    message: failure != null
                        ? l10n.eraseFailure(failure)
                        : erase.working
                        ? l10n.eraseWorking
                        : erase.applied
                        ? l10n.eraseAppliedHint
                        : l10n.eraseHint,
                    tone: failure == null
                        ? BrickTone.neutral
                        : BrickTone.danger,
                    icon: failure == null
                        ? Icons.info_outline
                        : Icons.error_outline,
                  ),
                  Expanded(
                    flex: 3,
                    child: EraseCanvas(pageId: pageId, page: page),
                  ),
                  Flexible(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: EraseToolbar(pageId: pageId),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
