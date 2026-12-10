import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/accent.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/document_view/presentation/page_viewer.dart';
import 'package:kora_scan/features/documents/domain/document_failure.dart';
import 'package:kora_scan/features/documents/presentation/document_controller.dart';
import 'package:kora_scan/features/documents/presentation/document_failure_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class PageViewerScreen extends ConsumerWidget {
  const new({required this.documentId, this.pageId, this.find, super.key});

  final String documentId;
  final String? pageId;
  final String? find;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(documentControllerProvider(documentId));
    return KoraDarkZone(
      accent: scanAccent,
      child: KoraScaffold(
        immersive: true,
        padded: false,
        body: switch (detail) {
          AsyncData(value: Ok(:final value)) when value.pages.isNotEmpty =>
            PageViewer(detail: value, pageId: pageId, find: find),
          AsyncData(value: Ok()) => KoraEmptyState(
            icon: Icons.description_outlined,
            title: l10n.documentsEmptyTitle,
          ),
          AsyncData(value: Err(:final failure)) => KoraEmptyState(
            icon: Icons.error_outline,
            title: l10n.documentFailure(failure),
          ),
          AsyncError() => KoraEmptyState(
            icon: Icons.error_outline,
            title: l10n.documentFailure(
              const DocumentUnexpected('app.unexpected'),
            ),
          ),
          AsyncLoading() => const Center(child: KoraSkeleton.line()),
        },
      ),
    );
  }
}
