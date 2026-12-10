import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/library/presentation/library_actions.dart';
import 'package:kora_scan/features/trash/domain/deleted_scan.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> confirmDeleteDocuments(
  BuildContext context,
  WidgetRef ref,
  List<ScanDocument> documents,
) async {
  if (documents.isEmpty) return false;
  final l10n = AppLocalizations.of(context);
  final count = documents.length;
  final confirmed = await KoraAlert.show<bool>(
    context,
    title: count == 1
        ? l10n.libraryDeleteOneTitle(documents.single.title)
        : l10n.libraryDeleteManyTitle(count),
    message: l10n.libraryDeleteMessage(count, keepDeletedDays),
    dismissible: true,
    actions: [
      KoraAlertAction(value: false, label: l10n.libraryCancel, isDefault: true),
      KoraAlertAction(
        value: true,
        label: count == 1
            ? l10n.libraryDeleteConfirm
            : l10n.libraryDeleteCount(count),
        destructive: true,
      ),
    ],
  );
  if (confirmed != true) return false;
  return await ref.read(libraryActionsProvider.notifier).delete(documents);
}
