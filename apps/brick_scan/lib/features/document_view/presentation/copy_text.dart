import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/data/document_view_providers.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/document_view/presentation/document_reading.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> copyDocumentText(
  BuildContext context,
  WidgetRef ref,
  String documentId,
) async {
  final reading = await ref.read(documentReadingProvider(documentId).future);
  if (!context.mounted) return;
  if (reading case Ok(:final value)) {
    await copyJoined(context, ref, joinReadings(value));
  }
}

Future<void> copyJoined(
  BuildContext context,
  WidgetRef ref,
  JoinedText joined,
) async {
  final l10n = AppLocalizations.of(context);
  if (joined.text.isEmpty) {
    BrickToast.show(context, message: l10n.documentBlockNoText);
    return;
  }
  await ref.read(textOutletProvider).copy(joined.text);
  if (!context.mounted) return;
  BrickToast.show(
    context,
    icon: Icons.content_copy_rounded,
    message: [
      l10n.documentCopied,
      if (joined.leftOut > 0) l10n.documentCopiedLeftOut(joined.leftOut),
      if (joined.unfinished > 0)
        l10n.documentCopiedUnfinished(joined.unfinished),
    ].join(' '),
  );
}
