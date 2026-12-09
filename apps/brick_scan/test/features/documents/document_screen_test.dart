import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'harness.dart';

Future<ScanDocument> _scan(
  MemoryDocumentRepository repository,
  int pages,
) async {
  final result = await repository.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: [for (var i = 0; i < pages; i++) '/tmp/$i.jpg'],
  );
  return (result as Ok<ScanDocument, Object>).value;
}

Future<DocumentDetail?> _detail(
  MemoryDocumentRepository repository,
  String id,
) async => switch (await repository.getDocument(id)) {
  Ok(:final value) => value,
  Err() => null,
};

Future<void> _pageAction(WidgetTester tester, int page, String action) async {
  await holdPage(tester, page);
  await tester.ensureVisible(find.text(action));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every page is shown with its number', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 3);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    expect(find.text('Lease'), findsOneWidget);
    expect(find.byType(BrickMediaTile), findsNWidgets(3));
  });

  testWidgets('moving a page later swaps it with the next one', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 3);
    final before = (await _detail(repository, scan.id))!.pages;
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await _pageAction(tester, 1, l10n.pageMoveLater);
    final after = (await _detail(repository, scan.id))!.pages;
    expect(after.map((p) => p.id), [before[1].id, before[0].id, before[2].id]);
  });

  testWidgets(
    'the first page offers no move earlier and the last no move later',
    (tester) async {
      final repository = MemoryDocumentRepository();
      final scan = await _scan(repository, 2);
      await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
      await holdPage(tester, 1);
      expect(find.text(l10n.pageMoveEarlier), findsNothing);
      expect(find.text(l10n.pageMoveLater), findsOneWidget);
    },
  );

  testWidgets('a chosen look is stored for the page', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await _pageAction(tester, 1, l10n.pageLookAction(l10n.lookCleanColour));
    await tester.tap(find.text(l10n.lookBlackWhite).last);
    await tester.pumpAndSettle();
    expect(
      (await _detail(repository, scan.id))!.pages.single.look,
      PageLook.blackWhite,
    );
  });

  testWidgets('a look pill restyles only the page on show', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await openMore(tester);
    await chooseInMenu(tester, l10n.documentToolEditPages);
    await tester.tap(find.text(l10n.lookGreyscale));
    await tester.pumpAndSettle();
    final pages = (await _detail(repository, scan.id))!.pages;
    expect(pages.first.look, PageLook.greyscale);
    expect(pages.last.look, isNot(PageLook.greyscale));
    expect(
      find.textContaining(l10n.lookGreyscale.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('a page size chosen for every page reaches every page', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await _pageAction(tester, 1, l10n.pageSizeAction(l10n.pageSizeAutomatic));
    await tester.tap(find.text(l10n.pageSizeIdCard));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.pageSizeEveryPage));
    await tester.pumpAndSettle();
    expect((await _detail(repository, scan.id))!.pages.map((p) => p.pageSize), [
      PageSize.idCard,
      PageSize.idCard,
    ]);
  });

  testWidgets('a confirmed page delete removes the page', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 2);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await _pageAction(tester, 2, l10n.pageDelete);
    await tester.tap(find.text(l10n.pageDelete).last);
    await tester.pumpAndSettle();
    expect(find.byType(BrickMediaTile), findsOneWidget);
    expect((await _detail(repository, scan.id))!.pages, hasLength(1));
  });

  testWidgets('deleting the only page is refused with an explanation', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await _pageAction(tester, 1, l10n.pageDelete);
    await tester.tap(find.text(l10n.pageDelete).last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.documentFailureLastPage), findsOneWidget);
    expect(find.byType(BrickMediaTile), findsOneWidget);
  });

  testWidgets('a confirmed scan delete removes it and leaves the screen', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    await pumpAt(tester, repository, AppRoutes.vault);
    final context = tester.element(find.byType(BrickScaffold));
    unawaited(GoRouterHelper(context).push(AppRoutes.documentPath(scan.id)));
    await tester.pumpAndSettle();
    await openMore(tester);
    await chooseInMenu(tester, l10n.documentToolDelete);
    await tester.tap(find.text(l10n.documentDelete).last);
    await tester.pumpAndSettle();
    expect(find.text('Lease'), findsNothing);
    expect(await _detail(repository, scan.id), isNull);
  });

  testWidgets('renaming shows the new title and undo restores the old one', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 1);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await tester.tap(find.bySemanticsLabel(l10n.documentTitleRename('Lease')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(BrickInput), ' Lease 2026 ');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.documentRenameSave));
    await tester.pumpAndSettle();
    expect(find.text('Lease 2026'), findsOneWidget);
    await tester.tap(find.text(l10n.documentUndo));
    await tester.pumpAndSettle();
    expect(find.text('Lease'), findsOneWidget);
  });

  testWidgets('a scan that no longer exists is explained', (tester) async {
    await pumpAt(
      tester,
      MemoryDocumentRepository(),
      AppRoutes.documentPath('gone'),
    );
    expect(find.text(l10n.documentFailureNotFound), findsOneWidget);
  });

  testWidgets('pages fit in dark, right-to-left, doubled text', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository, 3);
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(scan.id),
      stressed: true,
    );
    expect(find.byType(BrickMediaTile), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
}
