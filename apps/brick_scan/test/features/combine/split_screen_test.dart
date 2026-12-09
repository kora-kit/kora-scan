import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/combine/data/memory_combine_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'merge_harness.dart';

Future<String> _openLease(
  WidgetTester tester,
  MemoryCombineRepository combine, {
  int pages = 3,
  List<int> picked = const [],
  bool stressed = false,
}) async {
  final documents = MemoryDocumentRepository();
  final lease = await addDocument(documents, 'Lease', pages: pages);
  await pumpTool(
    tester,
    documents: documents,
    combine: combine,
    location: AppRoutes.splitLocation(lease.id, pageNumbers: picked),
    stressed: stressed,
  );
  return lease.id;
}

void main() {
  testWidgets('a bad range is explained and a good one names each part', (
    tester,
  ) async {
    final combine = MemoryCombineRepository();
    await _openLease(tester, combine);
    await tester.enterText(find.byType(TextField), '2-9');
    await tester.pumpAndSettle();
    expect(find.text(mergeL10n.exportSplitRangesInvalid(3)), findsOneWidget);
    await tester.tap(find.text(mergeL10n.exportSplitAction(0)));
    await tester.pumpAndSettle();
    expect(combine.splits, isEmpty);
    await tester.enterText(find.byType(TextField), '1-2, 3');
    await tester.pumpAndSettle();
    expect(
      find.text(mergeL10n.exportSplitResultRow(2, 1, 3, 3)),
      findsOneWidget,
    );
    await tester.tap(find.text(mergeL10n.exportSplitAction(2)));
    await tester.pumpAndSettle();
    final parts = combine.splits.single.parts;
    expect(parts.map((p) => p.range), [
      (first: 1, last: 2),
      (first: 3, last: 3),
    ]);
    expect(parts.map((p) => p.title), [
      mergeL10n.exportSplitPartPages('Lease', 1, 2),
      mergeL10n.exportSplitPartPage('Lease', 3),
    ]);
    expect(find.text('start'), findsOneWidget);
  });

  testWidgets('every page alone makes one document per page', (tester) async {
    final combine = MemoryCombineRepository();
    await _openLease(tester, combine, pages: 4);
    await tester.tap(find.text(mergeL10n.exportSplitModeEach));
    await tester.pumpAndSettle();
    await tester.tap(find.text(mergeL10n.exportSplitAction(4)));
    await tester.pumpAndSettle();
    expect(combine.splits.single.parts, hasLength(4));
  });

  testWidgets('picked pages in two groups become two documents', (
    tester,
  ) async {
    final combine = MemoryCombineRepository();
    await _openLease(tester, combine, pages: 4, picked: [1, 2]);
    await tester.tap(find.text(mergeL10n.exportSplitNewGroup(2)));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(mergeL10n.exportSplitPageFree(4)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(mergeL10n.exportSplitAction(2)));
    await tester.pumpAndSettle();
    expect(combine.splits.single.parts.map((p) => p.range), [
      (first: 1, last: 2),
      (first: 4, last: 4),
    ]);
  });

  testWidgets('a group with a gap blocks the split', (tester) async {
    final combine = MemoryCombineRepository();
    await _openLease(tester, combine, pages: 4, picked: [1, 3]);
    expect(find.text(mergeL10n.exportSplitGroupGap), findsOneWidget);
    await tester.tap(find.text(mergeL10n.exportSplitAction(0)));
    await tester.pumpAndSettle();
    expect(combine.splits, isEmpty);
  });

  testWidgets('the split screen fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    await _openLease(
      tester,
      MemoryCombineRepository(),
      picked: [1],
      stressed: true,
    );
    expect(tester.takeException(), isNull);
  });
}
