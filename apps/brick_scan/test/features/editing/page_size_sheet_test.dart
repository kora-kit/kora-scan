import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

void main() {
  testWidgets('a size chosen from the page menu shows paper in millimetres, '
      'is stored for that page only and undoes after the sheet closes', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 2);
    await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
    await tapText(tester, l10n.editingMore);
    await tapText(tester, l10n.pageSizeAction(l10n.pageSize(null)));
    expect(
      find.text(l10n.editingSizeMillimetres('210', '297')),
      findsOneWidget,
    );
    await tapText(tester, l10n.pageSize(PageSize.a4));
    final sized = (await detailOf(repository, id)).pages;
    expect(sized.map((p) => p.pageSize), [null, PageSize.a4]);
    await tester.tap(find.bySemanticsLabel(l10n.editingClose).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.undo_rounded));
    await tester.pumpAndSettle();
    final undone = (await detailOf(repository, id)).pages;
    expect(undone.map((p) => p.pageSize), [null, null]);
  });
}
