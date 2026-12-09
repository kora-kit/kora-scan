import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum DiscardChoice { keepEditing, discard, save }

abstract final class DiscardSheet {
  static Future<DiscardChoice> showTool(
    BuildContext context, {
    required bool canSave,
  }) async {
    final l10n = AppLocalizations.of(context);
    final choice = await BrickAlert.show<DiscardChoice>(
      context,
      title: l10n.editingDiscardTitle,
      message: l10n.editingDiscardMessage,
      dismissible: true,
      actions: [
        BrickAlertAction(
          value: DiscardChoice.keepEditing,
          label: l10n.editingKeepEditing,
          isDefault: true,
        ),
        if (canSave)
          BrickAlertAction(
            value: DiscardChoice.save,
            label: l10n.editingApplyChanges,
          ),
        BrickAlertAction(
          value: DiscardChoice.discard,
          label: l10n.editingDiscard,
          destructive: true,
        ),
      ],
    );
    return choice ?? DiscardChoice.keepEditing;
  }

  static Future<DiscardChoice> showSession(
    BuildContext context, {
    required int pageCount,
  }) async {
    final l10n = AppLocalizations.of(context);
    final choice = await BrickAlert.show<DiscardChoice>(
      context,
      title: l10n.editingSessionTitle,
      message: l10n.editingSessionMessage(pageCount),
      dismissible: true,
      actions: [
        BrickAlertAction(
          value: DiscardChoice.keepEditing,
          label: l10n.editingKeepEditing,
          isDefault: true,
        ),
        BrickAlertAction(
          value: DiscardChoice.save,
          label: l10n.editingSaveAsDocument,
        ),
        BrickAlertAction(
          value: DiscardChoice.discard,
          label: l10n.editingDiscardPages(pageCount),
          destructive: true,
        ),
      ],
    );
    return choice ?? DiscardChoice.keepEditing;
  }
}
