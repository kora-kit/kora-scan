import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/data/document_providers.dart';
import 'package:kora_scan/features/documents/domain/document_failure.dart';
import 'package:kora_scan/features/documents/domain/scan_page.dart';
import 'package:kora_scan/features/documents/presentation/document_failure_text.dart';
import 'package:kora_scan/features/editing/domain/page_edit.dart';
import 'package:kora_scan/features/editing/presentation/edit_history.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

abstract final class PageTools {
  static Future<DocumentFailure?> rotate(
    WidgetRef ref, {
    required String documentId,
    required List<String> pageIds,
    int quarterTurns = 1,
  }) => ref
      .read(editHistoryProvider(documentId).notifier)
      .apply(RotateEdit(pageIds: pageIds, quarterTurns: quarterTurns));

  static Future<void> chooseTurn(
    BuildContext context,
    WidgetRef ref, {
    required String documentId,
    required List<String> pageIds,
  }) async {
    final l10n = AppLocalizations.of(context);
    final turns = await KoraActionSheet.show<int>(
      context: context,
      title: l10n.editingTurn,
      cancelLabel: l10n.editingCancel,
      actions: [
        KoraSheetAction(
          value: 1,
          label: l10n.editingTurnRight,
          icon: Icons.rotate_right_rounded,
        ),
        KoraSheetAction(
          value: 3,
          label: l10n.editingTurnLeft,
          icon: Icons.rotate_left_rounded,
        ),
        KoraSheetAction(
          value: 2,
          label: l10n.editingTurnHalf,
          icon: Icons.sync_rounded,
        ),
      ],
    );
    if (turns == null) return;
    await rotate(
      ref,
      documentId: documentId,
      pageIds: pageIds,
      quarterTurns: turns,
    );
  }

  static Future<bool> delete(
    BuildContext context,
    WidgetRef ref, {
    required String documentId,
    required List<ScanPage> pages,
    required int pageCount,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (pages.isEmpty) return false;
    if (pages.length >= pageCount) {
      KoraToast.show(
        context,
        message: pageCount == 1
            ? l10n.editingLastPage
            : l10n.editingDeleteAllRefused,
        icon: Icons.info_outline,
        tone: KoraTone.warning,
      );
      return false;
    }
    final confirmed = await KoraConfirmSheet.show(
      context: context,
      title: l10n.editingDeletePagesTitle(pages.length),
      message: pages.length == 1
          ? l10n.pageDeleteMessage(pages.single.position + 1)
          : l10n.editingDeletePagesMessage(pages.length),
      confirmLabel: l10n.editingDeletePages(pages.length),
      cancelLabel: l10n.editingKeep,
    );
    if (!confirmed) return false;
    final repository = ref.read(documentRepositoryProvider);
    DocumentFailure? failure;
    for (final page in pages) {
      if (await repository.deletePage(documentId, page.id) case Err(
        failure: final f,
      )) {
        failure = f;
        break;
      }
    }
    await ref.read(editHistoryProvider(documentId).notifier).changed();
    if (failure != null && context.mounted) {
      KoraToast.show(
        context,
        message: l10n.documentFailure(failure),
        icon: Icons.error_outline,
        tone: KoraTone.danger,
      );
    }
    return failure == null;
  }

  static Future<DocumentFailure?> flattenOff(
    WidgetRef ref, {
    required String documentId,
    required String pageId,
  }) => ref
      .read(editHistoryProvider(documentId).notifier)
      .apply(FlattenEdit(pageId: pageId, on: false));
}
