import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

Future<void> _choose(WidgetTester tester, List<int> numbers) async {
  await tapText(tester, l10n.editingSelect);
  for (final number in numbers) {
    final label = l10n.editingPageTile(number, l10n.lookCleanColour);
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('turning chosen pages turns only them and one undo turns them '
      'back', (tester) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 3);
    await pumpEditing(tester, repository, AppRoutes.pagesPath(id));
    await _choose(tester, [1, 3]);
    await tapText(tester, l10n.editingTurnRight);
    final turned = (await detailOf(repository, id)).pages;
    expect(turned.map((p) => p.quarterTurns), [1, 0, 1]);
    await tester.tap(find.byIcon(Icons.undo_rounded));
    await tester.pumpAndSettle();
    final back = (await detailOf(repository, id)).pages;
    expect(back.map((p) => p.quarterTurns), [0, 0, 0]);
  });

  testWidgets('chosen pages moved to a position keep their order', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 4);
    final before = [
      for (final page in (await detailOf(repository, id)).pages) page.id,
    ];
    await pumpEditing(tester, repository, AppRoutes.pagesPath(id));
    await _choose(tester, [1, 2]);
    await tapText(tester, l10n.editingMoveTo);
    await tester.enterText(find.byType(EditableText), '9');
    await tapText(tester, l10n.editingMove);
    expect(find.text(l10n.editingMoveToInvalid(4)), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '3');
    await tapText(tester, l10n.editingMove);
    final after = [
      for (final page in (await detailOf(repository, id)).pages) page.id,
    ];
    expect(after, [before[2], before[3], before[0], before[1]]);
  });

  testWidgets('deleting every page is refused with the reason', (tester) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 2);
    await pumpEditing(tester, repository, AppRoutes.pagesPath(id));
    await _choose(tester, [1]);
    await tapText(tester, l10n.editingSelectAll);
    await tapText(tester, l10n.editingDelete);
    expect(find.text(l10n.editingDeleteAllRefused), findsOneWidget);
    expect((await detailOf(repository, id)).pages, hasLength(2));
    await letToastGo(tester);
  });

  testWidgets('deleting chosen pages asks with the count, then removes them', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 3);
    await pumpEditing(tester, repository, AppRoutes.pagesPath(id));
    await _choose(tester, [2, 3]);
    await tapText(tester, l10n.editingDelete);
    await tapText(tester, l10n.editingDeletePages(2));
    expect((await detailOf(repository, id)).pages, hasLength(1));
    expect(find.text(l10n.editingGridTitle(1)), findsOneWidget);
  });
}
