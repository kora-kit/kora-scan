import 'dart:async';

import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/editing_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditUndoBar extends ConsumerStatefulWidget {
  const new({required this.documentId, this.failuresOnly = false, super.key});

  final String documentId;
  final bool failuresOnly;

  @override
  ConsumerState<EditUndoBar> createState() => _EditUndoBarState();
}

class _EditUndoBarState extends ConsumerState<EditUndoBar> {
  Timer? _timer;

  EditHistoryProvider get _provider => editHistoryProvider(widget.documentId);

  void _restart() {
    _timer?.cancel();
    if (MediaQuery.accessibleNavigationOf(context)) return;
    final motion = context.brick.motion;
    _timer = Timer(motion.celebrate * 6, () {
      if (mounted) ref.read(_provider.notifier).settle();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(_provider.select((s) => s.serial), (_, _) => _restart());
    final history = ref.watch(_provider);
    final step = history.step;
    final latest = history.latest;
    final failure = history.failure;
    final message = failure != null
        ? l10n.documentFailure(failure)
        : !widget.failuresOnly && step != null && latest != null
        ? l10n.editStep(step, latest.kind)
        : null;
    return AnimatedSwitcher(
      duration: context.brick.motion.standard,
      child: message == null
          ? const SizedBox.shrink()
          : _UndoSurface(
              key: ValueKey(history.serial),
              message: message,
              danger: failure != null,
              onUndo: history.canUndo && failure == null
                  ? () => ref.read(_provider.notifier).undo()
                  : null,
            ),
    );
  }
}

class _UndoSurface extends StatelessWidget {
  const new({
    required this.message,
    required this.danger,
    required this.onUndo,
    super.key,
  });

  final String message;
  final bool danger;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final colors = tokens.colors;
    final onUndo = this.onUndo;
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceRaised,
          borderRadius: tokens.radius.large,
          border: Border.all(color: colors.outline),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: tokens.spacing.md,
            end: tokens.spacing.xs,
            top: tokens.spacing.xxs,
            bottom: tokens.spacing.xxs,
          ),
          child: Row(
            children: [
              Icon(
                danger ? Icons.error_outline : Icons.check_circle_outline,
                color: danger ? colors.danger : colors.success,
              ),
              SizedBox(width: tokens.spacing.sm),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(message, style: tokens.typography.body),
                ),
              ),
              if (onUndo != null)
                BrickButton(
                  label: l10n.editingUndo,
                  icon: Icons.undo_rounded,
                  variant: BrickButtonVariant.quiet,
                  size: BrickButtonSize.small,
                  onPressed: onUndo,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
