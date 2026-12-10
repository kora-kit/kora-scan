import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/text/domain/search_hit.dart';
import 'package:kora_scan/features/text/domain/text_failure.dart';
import 'package:kora_scan/features/text/presentation/marked_text.dart';
import 'package:kora_scan/features/text/presentation/search_controller.dart';
import 'package:kora_scan/features/text/presentation/text_failure_text.dart';
import 'package:kora_scan/features/text/presentation/text_queue.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends ConsumerWidget {
  const new({required this.folderId, super.key});

  final String? folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final ask = ref.watch(searchQueryProvider);
    final query = ref.read(searchQueryProvider.notifier);
    return KoraScaffold(
      title: l10n.searchTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(tokens.spacing.md),
            child: KoraInput(
              label: l10n.searchField,
              hint: l10n.searchHint,
              textInputAction: TextInputAction.search,
              onChanged: (text) =>
                  query.ask = (query: text, everywhere: ask.everywhere),
            ),
          ),
          if (folderId != null)
            Padding(
              padding: EdgeInsetsDirectional.only(start: tokens.spacing.md),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: KoraChip(
                  label: l10n.searchEverywhere,
                  icon: Icons.all_inbox_outlined,
                  selected: ask.everywhere,
                  onTap: () => query.ask = (
                    query: ask.query,
                    everywhere: !ask.everywhere,
                  ),
                ),
              ),
            ),
          Expanded(child: _Results(folderId: folderId)),
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const new({required this.folderId});

  final String? folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reading = ref.watch(textQueueProvider) != null;
    return KoraAsyncView<List<SearchHit>?>(
      state: switch (ref.watch(searchResultsProvider(folderId))) {
        AsyncData(value: Ok(:final value)) => KoraLoaded(value),
        AsyncData(value: Err(:final failure)) => KoraLoadFailed(failure),
        AsyncError() => const KoraLoadFailed(TextUnexpected('app.unexpected')),
        AsyncLoading() => const KoraLoading(),
      },
      isEmpty: (value) => value != null && value.isEmpty,
      data: (_, value) => value == null
          ? KoraEmptyState(
              icon: Icons.manage_search,
              title: l10n.searchStartTitle,
              message: l10n.searchStartMessage,
            )
          : _HitList(hits: value, query: ref.watch(searchQueryProvider).query),
      empty: (_) => KoraEmptyState(
        icon: Icons.search_off,
        title: l10n.searchNothingTitle,
        message: reading ? l10n.searchNothingStillReading : null,
      ),
      error: (_, failure) => KoraEmptyState(
        icon: Icons.error_outline,
        title: l10n.textFailure(
          failure is TextFailure ? failure : const TextUnexpected('app'),
        ),
      ),
    );
  }
}

class _HitList extends StatelessWidget {
  const new({required this.hits, required this.query});

  final String query;

  final List<SearchHit> hits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    return ListView(
      padding: EdgeInsets.all(tokens.spacing.md),
      children: [
        KoraSectionHeader(title: l10n.searchResults, detail: '${hits.length}'),
        KoraCard(
          padding: EdgeInsets.all(tokens.spacing.xs),
          child: Column(
            children: [
              for (final hit in hits)
                KoraListItem(
                  key: ValueKey(hit.document.id),
                  icon: Icons.description_rounded,
                  hue: KoraHue.accent,
                  title: hit.document.title,
                  below: switch (hit.excerpt) {
                    final excerpt? => MarkedText(
                      text: excerpt,
                      marks: hit.excerptMarks,
                    ),
                    null => Text(
                      l10n.searchTitleMatch,
                      style: tokens.typography.caption.copyWith(
                        color: tokens.colors.muted,
                      ),
                    ),
                  },
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(
                    hit.excerpt == null
                        ? AppRoutes.documentPath(hit.document.id)
                        : AppRoutes.foundLocation(hit.document.id, query),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
