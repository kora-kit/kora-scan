import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

Future<void> _act(WidgetTester tester, Finder on, String label) async {
  final node = tester.getSemantics(on);
  final labels = [
    for (final id
        in node.getSemanticsData().customSemanticsActionIds ?? <int>[])
      CustomSemanticsAction.getAction(id)?.label,
  ];
  expect(labels, contains(label));
  node.owner!.performAction(
    node.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
  );
  await tester.pumpAndSettle();
}

List<String> _shown(WidgetTester tester, List<String> titles) =>
    [...titles]..sort(
      (a, b) => tester
          .getTopLeft(find.text(a))
          .dy
          .compareTo(tester.getTopLeft(find.text(b)).dy),
    );

void main() {
  testWidgets('a screen reader can select a run of documents in one action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final world = LibraryWorld();
    for (final title in ['Lease', 'Receipt', 'Letter']) {
      await world.add(title);
    }
    await pumpLibrary(tester, world);
    final shown = _shown(tester, ['Lease', 'Receipt', 'Letter']);
    await tester.tap(find.bySemanticsLabel(l10n.librarySelectDocuments));
    await tester.pumpAndSettle();
    await _act(tester, card(shown[1]), l10n.librarySelectUpTo(shown[1]));
    expect(find.text(l10n.librarySelectedCount(2)), findsOneWidget);
    expect(
      tester.getSemantics(card(shown[2])).label,
      contains(l10n.libraryNotSelected(shown[2])),
    );
    await _act(tester, card(shown[2]), l10n.librarySelectUpTo(shown[2]));
    expect(find.text(l10n.librarySelectedCount(3)), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a screen reader can move and delete the selection from a row', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final world = LibraryWorld(folders: [folder(homeId, 'Home')]);
    final lease = await world.add('Lease');
    await world.add('Receipt');
    await pumpLibrary(tester, world);
    await tester.longPress(card('Lease'));
    await tester.pumpAndSettle();
    await _act(tester, card('Receipt'), l10n.libraryMoveCount(1));
    expect(find.text(l10n.libraryMoveTitle(1)), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(world.folderOf(lease.id), homeId);
    await tester.longPress(card('Receipt'));
    await tester.pumpAndSettle();
    await _act(tester, card('Receipt'), l10n.libraryDeleteCount(1));
    expect(find.text(l10n.libraryDeleteOneTitle('Receipt')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a screen reader can move the selection into a subfolder row', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final world = LibraryWorld(
      folders: [
        folder(homeId, 'Home'),
        ScanFolder(
          id: 'f-bills',
          name: 'Bills',
          parentId: homeId,
          createdAt: DateTime.utc(2026),
        ),
      ],
    );
    final water = await world.add('Water', folderId: homeId);
    await pumpLibrary(tester, world);
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    await tester.longPress(card('Water'));
    await tester.pumpAndSettle();
    await _act(
      tester,
      find.bySemanticsLabel(l10n.librarySubfolderLabel('Bills', 0)),
      l10n.libraryMoveSelectedInto(1, 'Bills'),
    );
    expect(world.folderOf(water.id), 'f-bills');
    handle.dispose();
  });
}
