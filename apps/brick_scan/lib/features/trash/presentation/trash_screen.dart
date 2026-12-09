import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';
import 'package:brick_scan/features/trash/presentation/trash_controller.dart';
import 'package:brick_scan/features/trash/presentation/trash_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _ItemAction { restore, remove }

class TrashScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends ConsumerState<TrashScreen> {
  TrashNotice? _notice;

  void _show(TrashNotice? notice) {
    if (mounted) setState(() => _notice = notice);
  }

  Future<void> _open(DeletedScan item) async {
    final l10n = AppLocalizations.of(context);
    final action = await BrickActionSheet.show<_ItemAction>(
      context: context,
      title: item.document.title,
      actions: [
        BrickSheetAction(
          value: _ItemAction.restore,
          label: l10n.trashRestore,
          icon: Icons.restore_outlined,
        ),
        BrickSheetAction(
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
        final confirmed = await BrickConfirmSheet.show(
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
    final confirmed = await BrickConfirmSheet.show(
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
        state is BrickLoaded<List<DeletedScan>> && state.value.isNotEmpty;
    return BrickScaffold(
      title: l10n.trashTitle,
      banner: notice == null
          ? null
          : BrickStatusBanner(
              message: l10n.trashNotice(notice),
              tone: notice is TrashActionFailed
                  ? BrickTone.danger
                  : BrickTone.neutral,
              icon: notice is TrashActionFailed
                  ? Icons.error_outline
                  : Icons.info_outline,
            ),
      primaryAction: hasItems
          ? BrickButton(
              label: l10n.trashEmptyAction,
              variant: BrickButtonVariant.danger,
              icon: Icons.delete_sweep_outlined,
              expand: true,
              onPressed: _empty,
            )
          : null,
      body: BrickAsyncView<List<DeletedScan>>(
        state: state,
        isEmpty: (value) => value.isEmpty,
        data: (_, value) => _DeletedList(items: value, onOpen: _open),
        empty: (_) => BrickEmptyState(
          icon: Icons.delete_outline,
          title: l10n.trashEmptyTitle,
          message: l10n.trashEmptyMessage(keepDeletedDays),
        ),
        error: (_, failure) => BrickEmptyState(
          icon: Icons.error_outline,
          title: l10n.trashFailure(failure as TrashFailure),
          action: BrickButton(
            label: l10n.trashRetry,
            onPressed: () => ref.invalidate(trashControllerProvider),
          ),
        ),
      ),
    );
  }
}

class _DeletedList extends StatelessWidget {
  const new({required this.items, required this.onOpen});

  final List<DeletedScan> items;
  final Future<void> Function(DeletedScan item) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => BrickListItem(
        key: ValueKey(items[index].document.id),
        icon: Icons.description_outlined,
        title: items[index].document.title,
        subtitle: l10n.trashDaysLeft(items[index].daysLeft),
        onTap: () => onOpen(items[index]),
      ),
    );
  }
}

BrickLoadState<List<DeletedScan>> _loadState(
  AsyncValue<Result<List<DeletedScan>, TrashFailure>> value,
) => switch (value) {
  AsyncData(value: Ok(:final value)) => BrickLoaded(value),
  AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
  AsyncError() => const BrickLoadFailed(TrashUnexpected('app.unexpected')),
  AsyncLoading() => const BrickLoading(),
};
