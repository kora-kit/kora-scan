import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/trash/domain/deleted_scan.dart';
import 'package:kora_scan/features/trash/domain/trash_failure.dart';
import 'package:kora_scan/features/trash/presentation/trash_controller.dart';
import 'package:kora_scan/features/trash/presentation/trash_parts.dart';
import 'package:kora_scan/features/trash/presentation/trash_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

enum _ItemAction { restore, remove }

class TrashScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends ConsumerState<TrashScreen> {
  TrashNotice? _notice;
  Set<String>? _selection;

  void _toggle(String id) {
    final selection = {...?_selection};
    if (!selection.remove(id)) selection.add(id);
    setState(() => _selection = selection);
  }

  Future<void> _restoreSelected() async {
    final ids = [...?_selection];
    if (ids.isEmpty) return;
    final notice = await ref
        .read(trashControllerProvider.notifier)
        .restoreMany(ids);
    if (!mounted) return;
    setState(() {
      _selection = null;
      _notice = notice;
    });
  }

  void _show(TrashNotice? notice) {
    if (mounted) setState(() => _notice = notice);
  }

  Future<void> _open(DeletedScan item) async {
    final l10n = AppLocalizations.of(context);
    final action = await KoraActionSheet.show<_ItemAction>(
      context: context,
      title: item.document.title,
      actions: [
        KoraSheetAction(
          value: _ItemAction.restore,
          label: l10n.trashRestore,
          icon: Icons.restore_outlined,
        ),
        KoraSheetAction(
          value: _ItemAction.remove,
          label: l10n.trashRemove,
          icon: Icons.delete_forever_outlined,
          destructive: true,
        ),
      ],
    );
    if (action == null || !mounted) return;
    final controller = ref.read(trashControllerProvider.notifier);
    switch (action) {
      case _ItemAction.restore:
        _show(await controller.restore(item.document.id));
      case _ItemAction.remove:
        final confirmed = await KoraConfirmSheet.show(
          context: context,
          title: l10n.trashRemoveTitle,
          message: l10n.trashRemoveMessage(item.document.title),
          confirmLabel: l10n.trashRemove,
          cancelLabel: l10n.trashKeep,
        );
        if (confirmed) _show(await controller.remove(item.document.id));
    }
  }

  Future<void> _empty() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await KoraConfirmSheet.show(
      context: context,
      title: l10n.trashEmptyConfirmTitle,
      message: l10n.trashEmptyConfirmMessage,
      confirmLabel: l10n.trashEmptyConfirm,
      cancelLabel: l10n.trashKeep,
    );
    if (!confirmed) return;
    _show(await ref.read(trashControllerProvider.notifier).empty());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = _loadState(ref.watch(trashControllerProvider));
    final notice = _notice;
    final hasItems =
        state is KoraLoaded<List<DeletedScan>> && state.value.isNotEmpty;
    return KoraScaffold(
      title: l10n.trashTitle,
      actions: [
        if (hasItems)
          KoraButton(
            label: _selection == null
                ? l10n.libraryTrashSelect
                : l10n.libraryCancel,
            variant: KoraButtonVariant.quiet,
            size: KoraButtonSize.small,
            onPressed: () => setState(
              () => _selection = _selection == null ? <String>{} : null,
            ),
          ),
      ],
      banner: notice == null
          ? null
          : KoraStatusBanner(
              message: l10n.trashNotice(notice),
              tone: notice is TrashActionFailed || notice is TrashManyFailed
                  ? KoraTone.danger
                  : KoraTone.neutral,
              icon: notice is TrashActionFailed || notice is TrashManyFailed
                  ? Icons.error_outline
                  : Icons.info_outline,
            ),
      primaryAction: !hasItems
          ? null
          : _selection != null
          ? KoraButton(
              label: l10n.libraryTrashRestoreSelected(_selection?.length ?? 0),
              icon: Icons.restore_rounded,
              expand: true,
              onPressed: (_selection?.isEmpty ?? true)
                  ? null
                  : _restoreSelected,
            )
          : KoraButton(
              label: l10n.trashEmptyAction,
              variant: KoraButtonVariant.danger,
              icon: Icons.delete_sweep_outlined,
              expand: true,
              onPressed: _empty,
            ),
      body: KoraAsyncView<List<DeletedScan>>(
        state: state,
        isEmpty: (value) => value.isEmpty,
        data: (_, value) => DeletedList(
          items: value,
          selection: _selection,
          onOpen: _open,
          onToggle: _toggle,
        ),
        empty: (_) => KoraEmptyState(
          icon: Icons.delete_outline,
          title: l10n.trashEmptyTitle,
          message: l10n.trashEmptyMessage(keepDeletedDays),
        ),
        error: (_, failure) => KoraEmptyState(
          icon: Icons.error_outline,
          title: l10n.trashFailure(failure as TrashFailure),
          action: KoraButton(
            label: l10n.trashRetry,
            onPressed: () => ref.invalidate(trashControllerProvider),
          ),
        ),
      ),
    );
  }
}

KoraLoadState<List<DeletedScan>> _loadState(
  AsyncValue<Result<List<DeletedScan>, TrashFailure>> value,
) => switch (value) {
  AsyncData(value: Ok(:final value)) => KoraLoaded(value),
  AsyncData(value: Err(:final failure)) => KoraLoadFailed(failure),
  AsyncError() => const KoraLoadFailed(TrashUnexpected('app.unexpected')),
  AsyncLoading() => const KoraLoading(),
};
