import 'package:brick_scan/features/editing/presentation/look_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class LookEditorBar extends StatelessWidget {
  const new({
    required this.editor,
    required this.saving,
    required this.onClose,
    required this.onDone,
    super.key,
  });

  final LookEditorState editor;
  final bool saving;
  final VoidCallback onClose;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.bar,
        border: Border(bottom: BorderSide(color: tokens.colors.separator)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: spacing.barHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm,
            vertical: spacing.xs,
          ),
          child: Row(
            children: [
              BrickIconButton(
                icon: Icons.close_rounded,
                label: l10n.editingCancel,
                onPressed: saving ? null : onClose,
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.editingLook,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.heading.copyWith(
                          color: tokens.colors.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      l10n.reviewPageOf(
                        editor.page.position + 1,
                        editor.pages.length,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.caption.copyWith(
                        color: tokens.colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: spacing.sm),
              BrickButton(
                label: l10n.editingDone,
                size: BrickButtonSize.small,
                loading: saving,
                onPressed: saving ? null : onDone,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
