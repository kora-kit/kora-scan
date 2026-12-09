import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class HistoryButtons extends ConsumerWidget {
  const new({required this.documentId, super.key});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = editHistoryProvider(documentId);
    final history = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrickIconButton(
          icon: Icons.undo_rounded,
          label: l10n.editingUndo,
          onPressed: history.canUndo ? notifier.undo : null,
        ),
        BrickIconButton(
          icon: Icons.redo_rounded,
          label: l10n.editingRedo,
          onPressed: history.canRedo ? notifier.redo : null,
        ),
      ],
    );
  }
}

class HistoryKeys extends ConsumerWidget {
  const new({required this.documentId, required this.child, super.key});

  final String documentId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.read(editHistoryProvider(documentId).notifier);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true):
            history.undo,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true):
            history.undo,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true):
            history.redo,
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): history.redo,
      },
      child: child,
    );
  }
}
