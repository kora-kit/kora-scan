import 'package:brick_scan/features/photo_save/data/photo_save_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> agreeToSaveToPhotos(BuildContext context, WidgetRef ref) async {
  if (await ref.read(photoSaverProvider).allowed()) return true;
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  return await BrickConfirmSheet.show(
    context: context,
    title: l10n.photoSaveExplainTitle,
    message: l10n.photoSaveExplainMessage,
    confirmLabel: l10n.photoSaveExplainContinue,
    cancelLabel: l10n.libraryCancel,
    destructive: false,
  );
}
