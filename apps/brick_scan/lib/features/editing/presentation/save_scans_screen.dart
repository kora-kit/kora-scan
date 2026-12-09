import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/editing/presentation/save_scan.dart';
import 'package:brick_scan/features/editing/presentation/save_scan_chips.dart';
import 'package:brick_scan/features/editing/presentation/save_scan_panel.dart';
import 'package:brick_scan/features/editing/presentation/save_scans_list.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SaveScansScreen extends ConsumerWidget {
  const new({required this.documentIds, super.key});

  final String documentIds;

  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.vault);
    }
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    if (await saveScans(context, ref, documentIds) && context.mounted) {
      _leave(context);
    }
  }

  Future<void> _close(BuildContext context, WidgetRef ref, int count) async {
    final l10n = AppLocalizations.of(context);
    final discard = await BrickAlert.show<bool>(
      context,
      title: l10n.saveScanDiscardTitle,
      message: l10n.saveScanDiscardMessage(count),
      dismissible: true,
      actions: [
        BrickAlertAction(
          value: false,
          label: l10n.editingKeepEditing,
          isDefault: true,
        ),
        BrickAlertAction(
          value: true,
          label: l10n.saveScanDiscardAll(count),
          destructive: true,
        ),
      ],
    );
    if (discard != true || !context.mounted) return;
    await ref.read(saveScanProvider(documentIds).notifier).discard();
    if (context.mounted) _leave(context);
  }

  BrickLoadState<List<DocumentDetail>> _load(WidgetRef ref, List<String> ids) {
    final details = <DocumentDetail>[];
    var loading = false;
    for (final id in ids) {
      switch (ref.watch(documentControllerProvider(id))) {
        case AsyncData(value: Ok(:final value)):
          details.add(value);
        case AsyncData(value: Err(:final failure)):
          return BrickLoadFailed(failure);
        case AsyncError():
          return const BrickLoadFailed(DocumentUnexpected('app'));
        case AsyncLoading():
          loading = true;
      }
    }
    return loading ? const BrickLoading() : BrickLoaded(details);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ids = scanIds(documentIds);
    final save = ref.watch(saveScanProvider(documentIds));
    final state = _load(ref, ids);
    final ready = state is BrickLoaded<List<DocumentDetail>>;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_close(context, ref, ids.length));
      },
      child: BrickScaffold(
        padded: false,
        title: l10n.saveScanTitle,
        actions: [
          BrickIconButton(
            icon: Icons.close_rounded,
            label: l10n.editingClose,
            onPressed: save.busy
                ? null
                : () => _close(context, ref, ids.length),
          ),
          BrickButton(
            label: l10n.editingSave,
            size: BrickButtonSize.small,
            loading: save.busy,
            onPressed: ready && save.valid ? () => _save(context, ref) : null,
          ),
        ],
        body: BrickAsyncView<List<DocumentDetail>>(
          state: state,
          isEmpty: (value) => value.isEmpty,
          data: (_, value) => Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: context.brick.spacing.sm,
                children: [
                  SaveFolderChip(
                    documentIds: documentIds,
                    documents: [for (final detail in value) detail.document],
                  ),
                  SaveFormatChip(documentIds: documentIds),
                ],
              ),
              Expanded(child: SaveScansList(details: value)),
            ],
          ),
          empty: (_) => BrickEmptyState(
            icon: Icons.description_outlined,
            title: l10n.documentsEmptyTitle,
          ),
          error: (_, failure) => BrickEmptyState(
            icon: Icons.error_outline,
            title: l10n.documentFailure(
              failure is DocumentFailure
                  ? failure
                  : const DocumentUnexpected('app'),
            ),
            action: BrickButton(
              label: l10n.vaultRetry,
              variant: BrickButtonVariant.secondary,
              onPressed: () {
                for (final id in ids) {
                  ref.invalidate(documentControllerProvider(id));
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
