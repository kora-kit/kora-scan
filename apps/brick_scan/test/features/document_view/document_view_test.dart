import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/document_view/data/memory_document_view_repository.dart';
import 'package:brick_scan/features/document_view/data/system_text_outlet.dart';
import 'package:brick_scan/features/document_view/domain/document_facts.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';

Future<DocumentDetail> _scan(
  MemoryDocumentRepository repository,
  int pages,
) async {
  final created = await repository.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: [for (var i = 0; i < pages; i++) '/tmp/$i.jpg'],
  );
  final id = switch (created) {
    Ok(:final value) => value.id,
    Err() => throw StateError('not created'),
  };
  return switch (await repository.getDocument(id)) {
    Ok(:final value) => value,
    Err() => throw StateError('not found'),
  };
}

PageLine _line(String text, {bool unsure = false}) =>
    (text: text, unsure: unsure, x: 0.1, y: 0.1, width: 0.5, height: 0.05);

MemoryTextRepository _texts(DocumentDetail scan, List<List<PageLine>> pages) =>
    MemoryTextRepository(
      documents: {
        scan.document.id: [for (final _ in pages) PageTextState.done],
      },
      lines: {
        for (final (index, lines) in pages.indexed) scan.pages[index].id: lines,
      },
    );

void main() {
  testWidgets('a blocked tool stays visible and says why when touched', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.document.id));
    final split = find.bySemanticsLabel(
      l10n.documentToolBlocked(
        l10n.documentToolSplit,
        l10n.documentBlockOnePage,
      ),
    );
    await tester.ensureVisible(split);
    await tester.tap(split);
    await tester.pump();
    expect(find.text(l10n.documentBlockOnePage), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('add pages offers the camera or pictures, and chosen pictures '
      'join the document as they are', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    final source = FakeImageSource()
      ..picks.add(const ImagesChosen(['/in/a.jpg', '/in/b.jpg']));
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(scan.document.id),
      source: source,
    );
    await openMore(tester);
    await chooseInMenu(tester, l10n.documentToolAddPages);
    expect(find.text(l10n.addPagesCamera), findsOneWidget);
    await tester.tap(find.text(l10n.addPagesPictures));
    await tester.pumpAndSettle();
    final grown = switch (await repository.getDocument(scan.document.id)) {
      Ok(:final value) => value,
      Err() => throw StateError('not found'),
    };
    expect(grown.pages, hasLength(3));
    expect(grown.pages.skip(1).map((p) => p.look), [
      PageLook.original,
      PageLook.original,
    ]);
    expect(grown.pages.skip(1).map((p) => p.corners), everyElement(isNull));
    expect(source.discarded, 1);
  });

  testWidgets('the more menu lists unavailable items with their reason', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.document.id));
    await openMore(tester);
    await tester.ensureVisible(find.text(l10n.documentToolContact));
    expect(find.text(l10n.documentToolContact), findsOneWidget);
    expect(find.text(l10n.documentBlockNotOnePage), findsOneWidget);
  });

  testWidgets('copy text leaves out unsure lines and says how many', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    final outlet = MemoryTextOutlet();
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(scan.document.id),
      outlet: outlet,
      texts: _texts(scan, [
        [_line('Monthly rent'), _line('7#q', unsure: true)],
        [_line('Deposit')],
      ]),
    );
    await openMore(tester);
    await tester.ensureVisible(find.text(l10n.documentToolCopyText).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.documentToolCopyText).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(outlet.copied, ['Monthly rent\n\nDeposit']);
    expect(
      find.textContaining(l10n.documentCopiedLeftOut(1), findRichText: true),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('the text screen marks unsure lines and pages not read yet', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentTextLocation(scan.document.id),
      texts: _texts(scan, [
        [_line('Monthly rent'), _line('7#q', unsure: true)],
        [],
      ]),
    );
    expect(find.text(l10n.documentPageOf(1, 2)), findsOneWidget);
    expect(find.text('Monthly rent'), findsOneWidget);
    expect(find.text(l10n.documentUnsureLine('7#q')), findsOneWidget);
    expect(find.text(l10n.documentReadWaiting), findsWidgets);
  });

  testWidgets('reading again sends the chosen languages', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    final texts = _texts(scan, [
      [_line('Bail')],
    ]);
    final facts = DocumentFacts(
      createdAt: importedAt,
      changedAt: importedAt,
      importedPdf: false,
      storedBytes: 2048,
      languages: const ['en'],
      supportedLanguages: const ['en', 'fr'],
      recogniserVersion: 'r1',
      markings: 0,
    );
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(scan.document.id),
      texts: texts,
      views: MemoryDocumentViewRepository(facts: {scan.document.id: facts}),
    );
    await openMore(tester);
    await chooseInMenu(tester, l10n.documentToolRecognition);
    await tester.tap(find.text(l10n.documentRecognitionAgain));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.documentLanguageFr));
    await tester.tap(find.text(l10n.documentLanguagesUse));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.documentRecognitionAgain).last);
    await tester.pumpAndSettle();
    expect(texts.again.single.languages, ['en', 'fr']);
  });

  testWidgets('details show the stored size and marks', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    final facts = DocumentFacts(
      createdAt: importedAt,
      changedAt: importedAt,
      importedPdf: true,
      storedBytes: 3 * 1024 * 1024,
      languages: const [],
      supportedLanguages: const ['en'],
      recogniserVersion: null,
      markings: 2,
    );
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(scan.document.id),
      views: MemoryDocumentViewRepository(facts: {scan.document.id: facts}),
    );
    await openMore(tester);
    await chooseInMenu(tester, l10n.documentToolInfo);
    expect(find.text(l10n.documentSizeMb('3.0')), findsOneWidget);
    expect(find.text(l10n.documentInfoImported), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.documentInfoMarkings));
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('look in the viewer opens the look editor, done saves the '
      'look and offers an undo that puts it back', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    final id = scan.document.id;
    Future<PageLook> stored() async =>
        switch (await repository.getDocument(id)) {
          Ok(:final value) => value.pages.first.look,
          Err() => throw StateError('not found'),
        };
    await pumpAt(tester, repository, AppRoutes.pageViewLocation(id));
    await tester.tap(find.bySemanticsLabel(l10n.documentPageLook).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.pageLook(PageLook.greyscale)));
    await tester.pumpAndSettle();
    expect(await stored(), PageLook.cleanColour);
    await tester.tap(find.text(l10n.editingDone));
    await tester.pumpAndSettle();
    expect(await stored(), PageLook.greyscale);
    expect(find.text(l10n.documentLookChanged), findsOneWidget);
    await tester.tap(find.text(l10n.documentUndo));
    await tester.pumpAndSettle();
    expect(await stored(), PageLook.cleanColour);
  });

  testWidgets('touching a page opens it and next moves on', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 3);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.document.id));
    await tester.tap(find.bySemanticsLabel(RegExp('^Page 1 of 3')).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.documentPageOf(1, 3)), findsWidgets);
    await tester.tap(find.bySemanticsLabel(l10n.documentNextPage));
    await tester.pumpAndSettle();
    expect(find.text(l10n.documentPageOf(2, 3)), findsWidgets);
  });

  testWidgets('find in the viewer counts the matches', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    final texts = MemoryTextRepository(
      found: [
        for (final page in scan.pages)
          (
            pageId: page.id,
            text: 'rent',
            x: 0.1,
            y: 0.1,
            width: 0.3,
            height: 0.05,
          ),
      ],
    );
    await pumpAt(
      tester,
      repository,
      AppRoutes.pageViewLocation(scan.document.id, find: 'rent'),
      texts: texts,
    );
    expect(find.text(l10n.documentFindCount(1, 2)), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.documentFindNext));
    await tester.pumpAndSettle();
    expect(find.text(l10n.documentFindCount(2, 2)), findsOneWidget);
  });

  testWidgets('viewer and text fit in dark, right-to-left, doubled text', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    await pumpAt(
      tester,
      repository,
      AppRoutes.pageViewLocation(scan.document.id),
      stressed: true,
    );
    expect(tester.takeException(), isNull);
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentTextLocation(scan.document.id),
      stressed: true,
      texts: _texts(scan, [
        [_line('Monthly rent')],
        [_line('Deposit')],
      ]),
    );
    expect(tester.takeException(), isNull);
  });
}
