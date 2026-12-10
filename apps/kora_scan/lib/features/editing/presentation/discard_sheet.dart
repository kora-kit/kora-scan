import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

enum DiscardChoice { keepEditing, discard, save }

abstract final class DiscardSheet {
  static Future<DiscardChoice> showTool(
    BuildContext context, {
    required bool canSave,
  }) async {
    final l10n = AppLocalizations.of(context);
    final choice = await KoraAlert.show<DiscardChoice>(
      context,
      title: l10n.editingDiscardTitle,
      message: l10n.editingDiscardMessage,
      dismissible: true,
      actions: [
        KoraAlertAction(
          value: DiscardChoice.keepEditing,
          label: l10n.editingKeepEditing,
          isDefault: true,
        ),
        if (canSave)
          KoraAlertAction(
            value: DiscardChoice.save,
            label: l10n.editingApplyChanges,
          ),
        KoraAlertAction(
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
    final choice = await KoraAlert.show<DiscardChoice>(
      context,
      title: l10n.editingSessionTitle,
      message: l10n.editingSessionMessage(pageCount),
      dismissible: true,
      actions: [
        KoraAlertAction(
          value: DiscardChoice.keepEditing,
          label: l10n.editingKeepEditing,
          isDefault: true,
        ),
        KoraAlertAction(
          value: DiscardChoice.save,
          label: l10n.editingSaveAsDocument,
        ),
        KoraAlertAction(
          value: DiscardChoice.discard,
          label: l10n.editingDiscardPages(pageCount),
          destructive: true,
        ),
      ],
    );
    return choice ?? DiscardChoice.keepEditing;
  }
}
