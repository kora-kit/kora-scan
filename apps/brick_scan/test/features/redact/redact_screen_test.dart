import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/redact/data/memory_redact_repository.dart';
import 'package:brick_scan/features/redact/data/redact_providers.dart';
import 'package:brick_scan/features/redact/domain/redact_failure.dart';
import 'package:brick_scan/features/redact/presentation/redact_failure_text.dart';
import 'package:brick_scan/features/redact/presentation/redact_screen.dart';
import 'package:brick_scan/features/sign/data/memory_sign_repository.dart';
import 'package:brick_scan/features/sign/data/sign_providers.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

typedef _Opened = ({
  MemoryDocumentRepository documents,
  String documentId,
  List<String> pages,
});

Future<_Opened> _open(
  WidgetTester tester,
  MemoryRedactRepository redact, {
  bool stressed = false,
  List<FoundLine> Function(List<String> pages)? found,
}) async {
  final documents = MemoryDocumentRepository();
  final created = await documents.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: ['/a.png', '/b.png'],
  );
  final lease = (created as Ok<ScanDocument, Object>).value;
  final opened = await documents.getDocument(lease.id);
  final pageIds = [
    for (final page in (opened as Ok<DocumentDetail, Object>).value.pages)
      page.id,
  ];
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => BrickScaffold(
          body: BrickButton(
            label: 'open',
            onPressed: () => context.push('/redact'),
          ),
        ),
      ),
      GoRoute(
        path: '/redact',
        builder: (_, _) => RedactScreen(documentId: lease.id),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        redactRepositoryProvider.overrideWithValue(redact),
        signRepositoryProvider.overrideWithValue(MemorySignRepository()),
        documentRepositoryProvider.overrideWithValue(documents),
        textRepositoryProvider.overrideWithValue(
          MemoryTextRepository(found: found?.call(pageIds) ?? const []),
        ),
      ],
      child: MaterialApp.router(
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
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  final detail = await documents.getDocument(lease.id);
  return (
    documents: documents,
    documentId: lease.id,
    pages: [
      for (final page in (detail as Ok<DocumentDetail, Object>).value.pages)
        page.id,
    ],
  );
}

Future<void> _dragOnPage(WidgetTester tester) async {
  final page = find.bySemanticsLabel(_l10n.redactPageLabel);
  final rect = tester.getRect(page);
  await tester.dragFrom(
    rect.topLeft + Offset(rect.width * 0.2, rect.height * 0.2),
    Offset(rect.width * 0.4, rect.height * 0.2),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('nothing can be saved until an area is marked', (tester) async {
    final redact = MemoryRedactRepository();
    await _open(tester, redact);
    await tester.tap(find.text(_l10n.redactSave));
    await tester.pumpAndSettle();
    expect(redact.redacted, isEmpty);
    expect(find.text(_l10n.redactNotice), findsOneWidget);
  });

  testWidgets('a dragged area is sent for its page inside the page', (
    tester,
  ) async {
    final redact = MemoryRedactRepository();
    final opened = await _open(tester, redact);
    await _dragOnPage(tester);
    expect(find.bySemanticsLabel(_l10n.redactBoxLabel), findsOneWidget);
    await tester.tap(find.text(_l10n.signNextPage));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_l10n.redactBoxLabel), findsNothing);
    await tester.tap(find.text(_l10n.redactAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.redactSave));
    await tester.pumpAndSettle();
    final sent = redact.redacted.single;
    expect(sent.documentId, opened.documentId);
    expect(sent.title, 'Lease (redacted)');
    expect([for (final box in sent.boxes) box.pageId], opened.pages);
    final dragged = sent.boxes.first;
    expect(dragged.x, closeTo(0.2, 0.05));
    expect(dragged.width, closeTo(0.4, 0.05));
    expect(dragged.height, closeTo(0.2, 0.05));
  });

  testWidgets('a removed box is not sent', (tester) async {
    final redact = MemoryRedactRepository();
    await _open(tester, redact);
    await tester.tap(find.text(_l10n.redactAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.redactRemove));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_l10n.redactBoxLabel), findsNothing);
    await _dragOnPage(tester);
    await tester.tap(find.text(_l10n.redactSave));
    await tester.pumpAndSettle();
    expect(redact.redacted.single.boxes, hasLength(1));
  });

  testWidgets('found words are boxed on every page and can be undone', (
    tester,
  ) async {
    final redact = MemoryRedactRepository();
    await _open(
      tester,
      redact,
      found: (pages) => [
        for (final page in pages)
          (
            pageId: page,
            text: 'Account 1234',
            x: 0.1,
            y: 0.2,
            width: 0.5,
            height: 0.05,
          ),
      ],
    );
    await tester.tap(find.text(_l10n.exportFindWords));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(BrickInput), 'Account');
    await tester.pump();
    await tester.tap(find.text(_l10n.exportFindAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.exportFindCount(2, 2)), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(_l10n.exportUndo));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_l10n.redactBoxLabel), findsNothing);
    await tester.tap(find.text(_l10n.exportFindWords));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(BrickInput), 'Account');
    await tester.pump();
    await tester.tap(find.text(_l10n.exportFindAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.redactSave));
    await tester.pumpAndSettle();
    final sent = redact.redacted.single.boxes;
    expect(sent.map((box) => box.pageId).toSet(), hasLength(2));
  });

  testWidgets('words that are not found are reported', (tester) async {
    await _open(tester, MemoryRedactRepository());
    await tester.tap(find.text(_l10n.exportFindWords));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(BrickInput), 'Nowhere');
    await tester.pump();
    await tester.tap(find.text(_l10n.exportFindAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.exportFindAction), findsNothing);
    expect(find.text(_l10n.exportFindNone), findsOneWidget);
  });

  testWidgets('after saving, the original is deleted only when chosen', (
    tester,
  ) async {
    for (final delete in [false, true]) {
      final redact = MemoryRedactRepository();
      final opened = await _open(tester, redact);
      await tester.tap(find.text(_l10n.redactAdd));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.redactSave));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.redactDoneTitle), findsOneWidget);
      await tester.tap(
        find.text(delete ? _l10n.redactDeleteSource : _l10n.redactKeepSource),
      );
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      final still = await opened.documents.getDocument(opened.documentId);
      expect(still is Ok, !delete);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a refusal is explained and the boxes are kept', (tester) async {
    final redact = MemoryRedactRepository(
      failure: const RedactPageUnreadable(),
    );
    await _open(tester, redact);
    await tester.tap(find.text(_l10n.redactAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.redactSave));
    await tester.pumpAndSettle();
    expect(
      find.text(_l10n.redactFailure(const RedactPageUnreadable())),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(_l10n.redactBoxLabel), findsOneWidget);
    expect(find.text(_l10n.redactDoneTitle), findsNothing);
  });

  testWidgets('stopping a running redaction returns to the boxes', (
    tester,
  ) async {
    final redact = MemoryRedactRepository(gate: Completer<void>());
    await _open(tester, redact);
    await tester.tap(find.text(_l10n.redactAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.redactSave));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text(_l10n.exportCancel));
    await tester.pump();
    redact.gate!.complete();
    await tester.pumpAndSettle();
    expect(redact.redacted, isEmpty);
    expect(find.bySemanticsLabel(_l10n.redactBoxLabel), findsOneWidget);
  });

  testWidgets('fits dark, right-to-left and double-size text', (tester) async {
    await _open(tester, MemoryRedactRepository(), stressed: true);
    await tester.tap(find.text(_l10n.redactAdd));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_l10n.redactRemove), findsOneWidget);
  });
}
