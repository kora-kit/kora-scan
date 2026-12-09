import 'package:brick_scan/features/combine/data/memory_combine_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'merge_harness.dart';

Finder _card(String title) => find.text(title).first;

Finder _menu(String title) => find.byWidgetPredicate(
  (widget) =>
      widget is BrickIconButton &&
      widget.label == mergeL10n.exportMergeRowMenu(title),
);

void main() {
  testWidgets('every document shows its pages as thumbnails to choose from', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final lease = await addDocument(documents, 'Lease', pages: 2);
    await addDocument(documents, 'Keys', folderId: bills.id);
    await pumpMerge(
      tester,
      documents: documents,
      combine: MemoryCombineRepository(),
      seed: [lease.id],
    );
    expect(
      find.bySemanticsLabel(mergeL10n.exportPageOfDocument(2, 'Lease')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(mergeL10n.exportPageOfDocument(3, 'Keys')),
      findsOneWidget,
    );
    expect(find.text('Bills'), findsOneWidget);
    expect(find.text(mergeL10n.exportMergeChosen(1, 2)), findsOneWidget);
  });

  testWidgets(
    'a page opens full size and the preview can choose its document',
    (tester) async {
      final documents = MemoryDocumentRepository();
      final lease = await addDocument(documents, 'Lease');
      await addDocument(documents, 'Keys', pages: 2);
      await pumpMerge(
        tester,
        documents: documents,
        combine: MemoryCombineRepository(),
        seed: [lease.id],
      );
      await tester.tap(
        find.bySemanticsLabel(mergeL10n.exportPageOfDocument(2, 'Keys')),
      );
      await tester.pumpAndSettle();
      expect(find.text(mergeL10n.exportViewerPosition(2, 2)), findsOneWidget);
      await tester.tap(find.text(mergeL10n.exportMergeChooseDocument('Keys')));
      await tester.pumpAndSettle();
      expect(find.text(mergeL10n.exportMergeChosen(2, 5)), findsOneWidget);
    },
  );

  testWidgets('next needs two documents', (tester) async {
    final documents = MemoryDocumentRepository();
    final lease = await addDocument(documents, 'Lease');
    await addDocument(documents, 'Keys');
    await pumpMerge(
      tester,
      documents: documents,
      combine: MemoryCombineRepository(),
      seed: [lease.id],
    );
    expect(find.text(mergeL10n.exportMergeChooseTwo), findsOneWidget);
    await tester.tap(_card('Lease'));
    await tester.pump();
    expect(find.text(mergeL10n.exportMergeChosen(0, 0)), findsOneWidget);
  });

  testWidgets('the merged order follows moves and lands on the new document', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final lease = await addDocument(documents, 'Lease', folderId: bills.id);
    final keys = await addDocument(documents, 'Keys', pages: 2);
    final deposit = await addDocument(documents, 'Deposit', pages: 1);
    final combine = MemoryCombineRepository();
    await pumpMerge(
      tester,
      documents: documents,
      combine: combine,
      seed: [lease.id],
    );
    await tester.tap(_card('Keys'));
    await tester.pump();
    await tester.tap(_card('Deposit'));
    await tester.pump();
    await tester.tap(find.text(mergeL10n.exportMergeNext(3)));
    await tester.pumpAndSettle();
    expect(find.text(mergeL10n.exportMergedPages(6)), findsWidgets);
    expect(
      find.bySemanticsLabel(mergeL10n.exportMergedPage(6, 6)),
      findsOneWidget,
    );
    await tester.tap(_menu('Deposit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(mergeL10n.exportMoveUp));
    await tester.pumpAndSettle();
    await tester.tap(find.text(mergeL10n.exportMergeAction(3)));
    await tester.pumpAndSettle();
    final merged = combine.merges.single;
    expect(merged.documentIds, [lease.id, deposit.id, keys.id]);
    expect(merged.title, mergeL10n.mergeDefaultTitle('Lease'));
    expect(merged.folderId, bills.id);
    expect(find.text('opened merged'), findsOneWidget);
  });

  testWidgets('a document taken out can be put back with undo', (tester) async {
    final documents = MemoryDocumentRepository();
    final lease = await addDocument(documents, 'Lease');
    final keys = await addDocument(documents, 'Keys');
    final deposit = await addDocument(documents, 'Deposit');
    await pumpMerge(
      tester,
      documents: documents,
      combine: MemoryCombineRepository(),
      seed: [lease.id, keys.id, deposit.id],
    );
    await tester.tap(find.text(mergeL10n.exportMergeNext(3)));
    await tester.pumpAndSettle();
    await tester.tap(_menu('Keys'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(mergeL10n.exportMergeRemove('Keys')));
    await tester.pumpAndSettle();
    expect(find.text(mergeL10n.exportMergedPages(6)), findsWidgets);
    await tester.tap(find.text(mergeL10n.exportUndo));
    await tester.pumpAndSettle();
    expect(find.text(mergeL10n.exportMergedPages(9)), findsWidgets);
  });

  testWidgets('a merge over the page limit cannot be confirmed', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final big = await addDocument(documents, 'Big', pages: 150);
    final more = await addDocument(documents, 'More', pages: 60);
    final combine = MemoryCombineRepository();
    await pumpMerge(
      tester,
      documents: documents,
      combine: combine,
      seed: [big.id, more.id],
    );
    await tester.tap(find.text(mergeL10n.exportMergeNext(2)));
    await tester.pumpAndSettle();
    expect(find.text(mergeL10n.exportMergeOverLimit(200)), findsOneWidget);
    await tester.tap(find.text(mergeL10n.exportMergeAction(2)));
    await tester.pumpAndSettle();
    expect(combine.merges, isEmpty);
  });

  testWidgets('closing with choices asks before discarding them', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final lease = await addDocument(documents, 'Lease');
    await addDocument(documents, 'Keys');
    await pumpMerge(
      tester,
      documents: documents,
      combine: MemoryCombineRepository(),
      seed: [lease.id],
    );
    await tester.tap(_card('Keys'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(mergeL10n.exportMergeClose));
    await tester.pumpAndSettle();
    expect(find.text(mergeL10n.exportMergeDiscardTitle), findsOneWidget);
    await tester.tap(find.text(mergeL10n.exportDiscard));
    await tester.pumpAndSettle();
    expect(find.text('start'), findsOneWidget);
  });

  testWidgets('the picker fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final lease = await addDocument(documents, 'Lease');
    final keys = await addDocument(documents, 'Keys');
    await pumpMerge(
      tester,
      documents: documents,
      combine: MemoryCombineRepository(),
      seed: [lease.id, keys.id],
      stressed: true,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(mergeL10n.exportMergeNext(2)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
