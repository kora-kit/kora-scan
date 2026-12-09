import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/presentation/facing_split_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

Future<void> _back(WidgetTester tester) async {
  await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('leaving a changed split asks, and discarding leaves the page '
      'whole', (tester) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    final page = (await detailOf(repository, id)).pages.single.id;
    await pumpEditing(tester, repository, AppRoutes.facingSplitPath(id, page));
    await tapText(tester, l10n.facingSplitRightFirst);
    await _back(tester);
    expect(find.text(l10n.editingDiscardTitle), findsOneWidget);
    await tapText(tester, l10n.editingDiscard);
    expect(find.byType(FacingSplitScreen), findsNothing);
    expect((await detailOf(repository, id)).pages, hasLength(1));
  });

  testWidgets('choosing apply from the leave question splits the page', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    final page = (await detailOf(repository, id)).pages.single.id;
    await pumpEditing(tester, repository, AppRoutes.facingSplitPath(id, page));
    await tapText(tester, l10n.facingSplitRightFirst);
    await _back(tester);
    await tapText(tester, l10n.editingApplyChanges);
    expect(find.byType(FacingSplitScreen), findsNothing);
    expect((await detailOf(repository, id)).pages, hasLength(2));
  });
}
