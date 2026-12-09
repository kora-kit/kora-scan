import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/presentation/combine_failure_text.dart';
import 'package:brick_scan/features/combine/presentation/combine_working.dart';
import 'package:brick_scan/features/combine/presentation/split_body.dart';
import 'package:brick_scan/features/combine/presentation/split_controller.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SplitScreen extends ConsumerWidget {
  const new({required this.documentId, this.picked = '', super.key});

  final String documentId;
  final String picked;

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final provider = splitControllerProvider(documentId, picked);
    final split = ref.read(provider);
    final controller = ref.read(provider.notifier);
    if (split.phase == SplitPhase.running) {
      await controller.cancel();
      return;
    }
    if (controller.changed) {
      final l10n = AppLocalizations.of(context);
      final discard = await BrickConfirmSheet.show(
        context: context,
        title: l10n.exportSplitDiscardTitle,
        message: l10n.exportSplitDiscardMessage,
        confirmLabel: l10n.exportDiscard,
        cancelLabel: l10n.exportKeepEditing,
      );
      if (!discard) return;
    }
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = splitControllerProvider(documentId, picked);
    ref.listen(provider, (previous, next) {
      if (next.phase == SplitPhase.done && previous?.phase != SplitPhase.done) {
        BrickToast.show(
          context,
          message: l10n.exportSplitDone(next.created),
          tone: BrickTone.success,
          live: true,
        );
        context.pop();
      }
    });
    final split = ref.watch(provider);
    final detail = ref.watch(documentControllerProvider(documentId));
    final failure = split.failure;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave(context, ref));
      },
      child: BrickScaffold(
        title: l10n.exportSplitTitle,
        padded: false,
        actions: [
          BrickIconButton(
            icon: Icons.close_rounded,
            label: l10n.exportSplitClose,
            onPressed: () => _leave(context, ref),
          ),
        ],
        banner: failure == null
            ? null
            : BrickStatusBanner(
                message: l10n.combineFailure(failure),
                tone: BrickTone.danger,
              ),
        body: split.phase == SplitPhase.running
            ? CombineWorking(
                label: l10n.exportSplitWorking,
                done: split.done,
                total: split.total,
                cancelling: split.cancelling,
                onCancel: ref.read(provider.notifier).cancel,
              )
            : BrickAsyncView<DocumentDetail>(
                state: switch (detail) {
                  AsyncData(value: Ok(:final value)) => BrickLoaded(value),
                  AsyncData(value: Err(:final failure)) => BrickLoadFailed(
                    failure,
                  ),
                  AsyncError(:final error) => BrickLoadFailed(error),
                  _ => const BrickLoading(),
                },
                empty: (_) => const SizedBox.shrink(),
                error: (_, failure) => BrickEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: l10n.exportSplitMissing,
                ),
                data: (_, value) => SplitBody(detail: value, picked: picked),
              ),
      ),
    );
  }
}
