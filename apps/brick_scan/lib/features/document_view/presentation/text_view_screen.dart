import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/document_view/data/document_view_providers.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/document_view/presentation/copy_text.dart';
import 'package:brick_scan/features/document_view/presentation/document_reading.dart';
import 'package:brick_scan/features/document_view/presentation/text_page_section.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
    return BrickScaffold(
      title: l10n.documentTextTitle,
      actions: [
        BrickIconButton(
          icon: Icons.search_rounded,
          label: l10n.documentFind,
          onPressed: () =>
              context.push(AppRoutes.pageViewLocation(documentId, find: '')),
        ),
        BrickIconButton(
          icon: Icons.ios_share_rounded,
          label: l10n.documentTextShare,
          onPressed: hasText
              ? () => ref.read(textOutletProvider).share(joined.text)
              : null,
        ),
        BrickIconButton(
          icon: Icons.content_copy_rounded,
          label: l10n.documentToolCopyText,
          onPressed: hasText ? () => copyJoined(context, ref, joined) : null,
        ),
      ],
      body: BrickAsyncView<List<PageReading>>(
        state: switch (reading) {
          AsyncData(value: Ok(:final value)) => BrickLoaded(value),
          AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
          AsyncError() => const BrickLoadFailed(
            DocumentUnexpected('app.unexpected'),
          ),
          AsyncLoading() => const BrickLoading(),
        },
        isEmpty: (value) => !value.any((page) => page.lines.isNotEmpty),
        empty: (_) => BrickEmptyState(
          icon: Icons.text_snippet_outlined,
          title: l10n.documentTextEmptyTitle,
          message: l10n.documentTextEmptyMessage,
        ),
        error: (_, failure) => BrickEmptyState(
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
