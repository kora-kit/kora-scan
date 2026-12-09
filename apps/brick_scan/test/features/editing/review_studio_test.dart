import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

void main() {
  testWidgets(
    'a turn made in the studio shows no notice and is undone from the top',
    (tester) async {
      final repository = MemoryDocumentRepository();
      final id = await scanOf(repository, 2);
      await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
      await tapText(tester, l10n.editingTurnRight);
      expect((await detailOf(repository, id)).pages.last.quarterTurns, 1);
      expect(find.text(l10n.editingKindRotate), findsNothing);
      expect(find.text(l10n.editingUndo), findsNothing);
      await tester.tap(find.byIcon(Icons.undo_rounded));
      await tester.pumpAndSettle();
      expect((await detailOf(repository, id)).pages.last.quarterTurns, 0);
      await tester.tap(find.byIcon(Icons.redo_rounded));
      await tester.pumpAndSettle();
      expect((await detailOf(repository, id)).pages.last.quarterTurns, 1);
    },
  );

  testWidgets('a look used for every page is taken back by one undo', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 3);
    final before = [
      for (final page in (await detailOf(repository, id)).pages) page.look,
    ];
    await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
    await tapText(tester, l10n.editingLook);
    await tapText(tester, l10n.pageLook(PageLook.greyscale));
    await tapText(tester, l10n.adjustLookEveryPage);
    expect([
      for (final page in (await detailOf(repository, id)).pages) page.look,
    ], before);
    await tapText(tester, l10n.editingDone);
    final looks = [
      for (final page in (await detailOf(repository, id)).pages) page.look,
    ];
    expect(looks, everyElement(PageLook.greyscale));
    await tester.tap(find.byIcon(Icons.undo_rounded));
    await tester.pumpAndSettle();
    expect([
      for (final page in (await detailOf(repository, id)).pages) page.look,
    ], before);
  });

  testWidgets('moving a page later from its menu changes the order', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 3);
    final first = (await detailOf(repository, id)).pages.first.id;
    await pumpEditing(
      tester,
      repository,
      AppRoutes.reviewLocation(id, pageId: first),
    );
    await tapText(tester, l10n.editingMore);
    await tapText(tester, l10n.pageMoveLater);
    expect((await detailOf(repository, id)).pages[1].id, first);
    await tester.tap(find.byIcon(Icons.undo_rounded));
    await tester.pumpAndSettle();
    expect((await detailOf(repository, id)).pages.first.id, first);
  });

  testWidgets('the only page is not deleted and the reason is shown', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
    await tapText(tester, l10n.editingDelete);
    expect(find.text(l10n.editingLastPage), findsOneWidget);
    expect((await detailOf(repository, id)).pages, hasLength(1));
    await letToastGo(tester);
  });

  testWidgets('a PDF page offers no crop and names why corners are absent', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    repository.makePdfPage(id, 0);
    await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
    expect(find.text(l10n.editingCrop), findsNothing);
    await tapText(tester, l10n.editingMore);
    await tapText(tester, l10n.editingNotForPdf(l10n.pageAdjustCorners));
    expect(find.text(l10n.editingNotForPdfReason), findsOneWidget);
    await letToastGo(tester);
  });

  testWidgets('closing a fresh scan offers to save before discarding', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 2);
    await pumpEditing(
      tester,
      repository,
      AppRoutes.reviewLocation(id, fresh: true),
    );
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text(l10n.editingSaveAsDocument), findsOneWidget);
    await tapText(tester, l10n.editingKeepEditing);
    expect(await repository.getDocument(id), isA<Ok<Object, Object>>());
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.editingDiscardPages(2));
    expect(await repository.getDocument(id), isA<Err<Object, Object>>());
    expect(find.text(l10n.editingTurnRight), findsNothing);
  });

  testWidgets('the studio fits at double text size in right-to-left', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 3);
    await pumpEditing(
      tester,
      repository,
      AppRoutes.reviewLocation(id),
      stressed: true,
    );
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.editingTurnRight), findsOneWidget);
  });
}
