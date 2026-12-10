import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/photo_save/data/photo_save_providers.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> agreeToSaveToPhotos(BuildContext context, WidgetRef ref) async {
  if (await ref.read(photoSaverProvider).allowed()) return true;
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  return await KoraConfirmSheet.show(
    context: context,
    title: l10n.photoSaveExplainTitle,
    message: l10n.photoSaveExplainMessage,
    confirmLabel: l10n.photoSaveExplainContinue,
    cancelLabel: l10n.libraryCancel,
    destructive: false,
  );
}
