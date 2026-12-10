import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/document_view/data/document_view_providers.dart';
import 'package:kora_scan/features/document_view/domain/page_reading.dart';
import 'package:kora_scan/features/document_view/presentation/copy_text.dart';
import 'package:kora_scan/features/document_view/presentation/document_reading.dart';
import 'package:kora_scan/features/document_view/presentation/text_page_section.dart';
import 'package:kora_scan/features/documents/domain/document_failure.dart';
import 'package:kora_scan/features/documents/presentation/document_failure_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class TextViewScreen extends ConsumerWidget {
  const new({required this.documentId, this.pageId, super.key});

  final String documentId;
  final String? pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reading = ref.watch(documentReadingProvider(documentId));
    final readings = switch (reading) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final joined = readings == null ? null : joinReadings(readings);
    final hasText = joined != null && joined.text.isNotEmpty;
    return KoraScaffold(
      title: l10n.documentTextTitle,
      actions: [
        KoraIconButton(
          icon: Icons.search_rounded,
          label: l10n.documentFind,
          onPressed: () =>
              context.push(AppRoutes.pageViewLocation(documentId, find: '')),
        ),
        KoraIconButton(
          icon: Icons.ios_share_rounded,
          label: l10n.documentTextShare,
          onPressed: hasText
              ? () => ref.read(textOutletProvider).share(joined.text)
              : null,
        ),
        KoraIconButton(
          icon: Icons.content_copy_rounded,
          label: l10n.documentToolCopyText,
          onPressed: hasText ? () => copyJoined(context, ref, joined) : null,
        ),
      ],
      body: KoraAsyncView<List<PageReading>>(
        state: switch (reading) {
          AsyncData(value: Ok(:final value)) => KoraLoaded(value),
          AsyncData(value: Err(:final failure)) => KoraLoadFailed(failure),
          AsyncError() => const KoraLoadFailed(
            DocumentUnexpected('app.unexpected'),
          ),
          AsyncLoading() => const KoraLoading(),
        },
        isEmpty: (value) => !value.any((page) => page.lines.isNotEmpty),
        empty: (_) => KoraEmptyState(
          icon: Icons.text_snippet_outlined,
          title: l10n.documentTextEmptyTitle,
          message: l10n.documentTextEmptyMessage,
        ),
        error: (_, failure) => KoraEmptyState(
          icon: Icons.error_outline,
          title: l10n.documentFailure(
            failure is DocumentFailure
                ? failure
                : const DocumentUnexpected('app'),
          ),
        ),
        data: (_, value) => SelectionArea(
          child: ListView(
            children: [
              for (final page in value)
                TextPageSection(
                  reading: page,
                  count: value.length,
                  onOpen: () => context.push(
                    AppRoutes.pageViewLocation(
                      documentId,
                      pageId: page.page.id,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
