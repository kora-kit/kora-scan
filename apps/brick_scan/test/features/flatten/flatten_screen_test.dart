import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/flatten/data/flatten_providers.dart';
import 'package:brick_scan/features/flatten/data/memory_flatten_repository.dart';
import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_all_screen.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

Future<void> _open(
  WidgetTester tester,
  MemoryFlattenRepository repository,
  Widget screen, {
  MemoryDocumentRepository? documents,
  bool stressed = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        flattenRepositoryProvider.overrideWithValue(repository),
        documentRepositoryProvider.overrideWithValue(
          documents ?? MemoryDocumentRepository(),
        ),
      ],
      child: MaterialApp(
        theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
        builder: stressed
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              )
            : null,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<(MemoryDocumentRepository, String, List<String>)> _scan(
  int pages,
) async {
  final documents = MemoryDocumentRepository();
  final created = await documents.createFromImages(
    folderId: null,
    title: 'Ledger',
    imagePaths: [for (var i = 0; i < pages; i++) 'p$i.png'],
  );
  final id = (created as Ok<ScanDocument, DocumentFailure>).value.id;
  final found = await documents.getDocument(id);
  final detail = (found as Ok<DocumentDetail, DocumentFailure>).value;
  return (documents, id, [for (final page in detail.pages) page.id]);
}

void main() {
  testWidgets('a kept flattening opened for a document can be undone', (
    tester,
  ) async {
    final (documents, id, pages) = await _scan(2);
    final repository = MemoryFlattenRepository(pages: pages);
    await _open(
      tester,
      repository,
      FlattenScreen(pageId: pages[1], documentId: id),
      documents: documents,
    );
    await tester.tap(find.text(_l10n.flattenKeep));
    await tester.pumpAndSettle();
    expect(repository.flattened, {pages[1]});
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Navigator)),
    );
    await container.read(editHistoryProvider(id).notifier).undo();
    expect(repository.flattened, isEmpty);
  });

  testWidgets('the flattened page is shown first and kept only on request', (
    tester,
  ) async {
    final repository = MemoryFlattenRepository();
    await _open(tester, repository, const FlattenScreen(pageId: 'p1'));
    expect(find.bySemanticsLabel(_l10n.flattenAfterLabel), findsOneWidget);
    await tester.tap(find.text(_l10n.flattenShowBefore));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_l10n.flattenBeforeLabel), findsOneWidget);
    expect(repository.flattened, isEmpty);
    await tester.tap(find.text(_l10n.flattenKeep));
    await tester.pumpAndSettle();
    expect(repository.flattened, {'p1'});
  });

  testWidgets('a page that cannot be flattened says so and offers no keep', (
    tester,
  ) async {
    final repository = MemoryFlattenRepository(cannot: {'p1'});
    await _open(tester, repository, const FlattenScreen(pageId: 'p1'));
    expect(find.text(_l10n.flattenNothingToGoBy), findsOneWidget);
    expect(find.text(_l10n.flattenUnchanged), findsOneWidget);
    expect(find.text(_l10n.flattenKeep), findsNothing);
  });

  testWidgets('a failed keep is explained and can be tried again', (
    tester,
  ) async {
    final repository = MemoryFlattenRepository();
    await _open(tester, repository, const FlattenScreen(pageId: 'p1'));
    repository.failure = const FlattenPageMissing();
    await tester.tap(find.text(_l10n.flattenKeep));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.flattenPageMissing), findsOneWidget);
    repository.failure = null;
    await tester.tap(find.text(_l10n.flattenKeep));
    await tester.pumpAndSettle();
    expect(repository.flattened, {'p1'});
  });

  testWidgets('every page is flattened and the ones left alone are numbered', (
    tester,
  ) async {
    final (documents, id, pages) = await _scan(3);
    final repository = MemoryFlattenRepository(
      pages: pages,
      cannot: {pages[1]},
    );
    await _open(
      tester,
      repository,
      FlattenAllScreen(documentId: id),
      documents: documents,
    );
    await tester.tap(find.text(_l10n.flattenAllStart));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.flattenAllDone(2)), findsOneWidget);
    expect(find.text(_l10n.flattenAllRefused(1, '2')), findsOneWidget);
    expect(repository.flattened, {pages[0], pages[2]});
    await tester.tap(find.text(_l10n.flattenAllStop));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.flattenAllStopped(3)), findsOneWidget);
    expect(repository.flattened, isEmpty);
  });

  testWidgets('a running flatten shows progress and can be cancelled', (
    tester,
  ) async {
    final (documents, id, pages) = await _scan(2);
    final repository = MemoryFlattenRepository(pages: pages)
      ..gate = Completer<void>();
    await _open(
      tester,
      repository,
      FlattenAllScreen(documentId: id),
      documents: documents,
    );
    await tester.tap(find.text(_l10n.flattenAllStart));
    await tester.pump();
    await tester.pump();
    repository.report(1, 2);
    await tester.pump();
    expect(find.text(_l10n.flattenAllProgress(1, 2)), findsOneWidget);
    await tester.tap(find.text(_l10n.flattenAllCancel));
    await tester.pump();
    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text(_l10n.flattenAllCancelled(0)), findsOneWidget);
    expect(repository.flattened, isEmpty);
  });

  testWidgets('both screens fit in dark, right-to-left, doubled text', (
    tester,
  ) async {
    final (documents, id, pages) = await _scan(3);
    final repository = MemoryFlattenRepository(
      pages: pages,
      cannot: {pages[0], pages[2]},
    );
    await _open(
      tester,
      repository,
      FlattenScreen(pageId: pages[1]),
      stressed: true,
    );
    expect(tester.takeException(), isNull);
    await _open(
      tester,
      repository,
      FlattenAllScreen(documentId: id),
      documents: documents,
      stressed: true,
    );
    await tester.tap(find.text(_l10n.flattenAllStart));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_l10n.flattenAllRefused(2, '1, 3')), findsOneWidget);
  });
}
