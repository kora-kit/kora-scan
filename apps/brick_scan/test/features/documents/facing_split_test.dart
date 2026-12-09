import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

Future<(MemoryDocumentRepository, String, String)> _book() async {
  final repository = MemoryDocumentRepository();
  final created = await repository.createFromImages(
    folderId: null,
    title: 'Book',
    imagePaths: ['/tmp/spread.jpg'],
  );
  final document = (created as Ok<ScanDocument, Object>).value;
  final detail = await repository.getDocument(document.id);
  final page = (detail as Ok<DocumentDetail, Object>).value.pages.single;
  return (repository, document.id, page.id);
}

Future<int> _pageCount(MemoryDocumentRepository repository, String id) async =>
    switch (await repository.getDocument(id)) {
      Ok(:final value) => value.pages.length,
      Err() => -1,
    };

void main() {
  testWidgets('splitting from the page actions leaves two pages', (
    tester,
  ) async {
    final (repository, document, _) = await _book();
    await pumpAt(tester, repository, AppRoutes.documentPath(document));
    await tester.tap(find.text(l10n.pageLabel(1)).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.facingSplitAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.facingSplitConfirm));
    await tester.pumpAndSettle();
    expect(await _pageCount(repository, document), 2);
    expect(find.byType(BrickMediaTile), findsNWidgets(2));
  });

  testWidgets('a screen reader moves the split line in steps', (tester) async {
    final semantics = tester.ensureSemantics();
    final (repository, document, page) = await _book();
    await pumpAt(tester, repository, AppRoutes.facingSplitPath(document, page));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    final line = find.bySemanticsLabel(l10n.facingSplitLine);
    expect(tester.getSemantics(line).value, l10n.facingSplitPosition(50));
    final node = tester.getSemantics(line);
    node.owner!.performAction(node.id, SemanticsAction.increase);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(line).value, l10n.facingSplitPosition(55));
    semantics.dispose();
  });

  testWidgets('the split screen fits large text in right-to-left layout', (
    tester,
  ) async {
    final (repository, document, page) = await _book();
    await pumpAt(
      tester,
      repository,
      AppRoutes.facingSplitPath(document, page),
      stressed: true,
    );
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.facingSplitRightFirst), findsOneWidget);
  });
}
