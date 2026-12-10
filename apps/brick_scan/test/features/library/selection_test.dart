import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'library_harness.dart';

Set<int> _rowTops(WidgetTester tester, List<String> labels) => {
  for (final label in labels) tester.getTopLeft(find.text(label)).dy.round(),
};

Future<LibraryWorld> _three(
  WidgetTester tester, {
  LibraryView? view,
  bool stressed = false,
}) async {
  final world = LibraryWorld(folders: [folder(homeId, 'Home')]);
  if (view != null) world.preferences.view = view;
  await world.add('Lease');
  await world.add('Receipt');
  await world.add('Letter');
  await pumpLibrary(tester, world, stressed: stressed);
  return world;
}

Future<void> _tick(WidgetTester tester, String title) async {
  final box = find.descendant(
    of: card(title),
    matching: find.byType(BrickCheckbox),
  );
  await tester.ensureVisible(card(title));
  await tester.pumpAndSettle();
  if (box.evaluate().isEmpty) {
    await tester.longPress(card(title));
  } else {
    await tester.tap(box);
  }
  await tester.pumpAndSettle();
}

List<String> _order(WidgetTester tester) {
  final tops = {
    for (final title in ['Lease', 'Receipt', 'Letter'])
      title: tester.getTopLeft(find.text(title)).dy,
  };
  return tops.keys.toList()..sort((a, b) => tops[a]!.compareTo(tops[b]!));
}

void main() {
  for (final stressed in [false, true]) {
    final where = stressed ? 'at double text, right to left' : 'as they come';
    testWidgets('one document has six actions on one row at 320 wide, $where', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _three(tester, stressed: stressed);
      await _tick(tester, 'Lease');
      expect(
        _rowTops(tester, [
          l10n.libraryActionMove,
          l10n.documentToolRename,
          l10n.libraryActionShare,
          l10n.libraryPin,
          l10n.libraryActionDelete,
          l10n.libraryActionMore,
        ]),
        hasLength(1),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'two documents have six actions on one row at 320 wide, $where',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await _three(tester, stressed: stressed);
        await _tick(tester, 'Lease');
        await _tick(tester, 'Receipt');
        expect(
          _rowTops(tester, [
            l10n.libraryActionMove,
            l10n.libraryActionMerge,
            l10n.libraryActionShare,
            l10n.libraryPin,
            l10n.libraryActionDelete,
            l10n.libraryActionMore,
          ]),
          hasLength(1),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('holding a row starts selection with that row ticked', (
    tester,
  ) async {
    await _three(tester);
    expect(find.byType(BrickCheckbox), findsNothing);
    await _tick(tester, 'Lease');
    expect(find.byType(BrickCheckbox), findsNWidgets(3));
    expect(find.text(l10n.librarySelectedCount(1)), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.libraryScan), findsNothing);
  });

  testWidgets('holding a card in the grid starts selection too', (
    tester,
  ) async {
    await _three(tester, view: const LibraryView(layout: LibraryLayout.grid));
    await _tick(tester, 'Receipt');
    expect(find.text(l10n.librarySelectedCount(1)), findsOneWidget);
  });

  testWidgets('Select in the top bar and in the more menu start selection', (
    tester,
  ) async {
    await _three(tester);
    await tester.tap(find.byIcon(Icons.checklist_rounded));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(0)), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.libraryCancelSelection));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.libraryMoreOptions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.librarySelectDocuments));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(0)), findsOneWidget);
  });

  testWidgets('back leaves selection before it leaves the library', (
    tester,
  ) async {
    await _three(tester);
    await _tick(tester, 'Lease');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(l10n.libraryScan), findsOneWidget);
    expect(find.text('Lease'), findsOneWidget);
  });

  testWidgets('select all flips to select none and back', (tester) async {
    await _three(tester);
    await _tick(tester, 'Lease');
    await tester.tap(find.bySemanticsLabel(l10n.librarySelectAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(3)), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.librarySelectNone));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(0)), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.librarySelectAll), findsOneWidget);
  });

  testWidgets('one selected document is renamed from the bar', (tester) async {
    await _three(tester);
    await _tick(tester, 'Lease');
    expect(find.text(l10n.libraryActionMerge), findsNothing);
    await tester.tap(find.text(l10n.documentToolRename));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rent contract');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.documentRenameSave));
    await tester.pumpAndSettle();
    expect(find.text('Rent contract'), findsOneWidget);
    expect(find.text('Lease'), findsNothing);
    expect(find.bySemanticsLabel(l10n.libraryScan), findsOneWidget);
  });

  testWidgets('two selected documents offer merge where rename was', (
    tester,
  ) async {
    await _three(tester);
    await _tick(tester, 'Lease');
    await tester.tap(find.text('Receipt'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.documentToolRename), findsNothing);
    expect(find.text(l10n.librarySelectedCount(2)), findsOneWidget);
    await tester.tap(find.text(l10n.libraryActionMerge));
    await tester.pumpAndSettle();
    expect(find.textContaining('merge-'), findsOneWidget);
  });

  testWidgets('selected documents are shared together', (tester) async {
    await _three(tester);
    await _tick(tester, 'Lease');
    await tester.tap(find.text('Letter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryActionShare));
    await tester.pumpAndSettle();
    expect(find.byType(ExportSheet), findsOneWidget);
  });

  testWidgets('selected documents are deleted together and Undo restores', (
    tester,
  ) async {
    final world = await _three(tester);
    Future<int> binned() async =>
        ((await world.trash.list()) as Ok<List<DeletedScan>, Object>)
            .value
            .length;
    await _tick(tester, 'Lease');
    await tester.tap(find.text('Letter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryActionDelete));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryDeleteCount(2)));
    await tester.pumpAndSettle();
    expect(find.text('Lease'), findsNothing);
    expect(find.text('Letter'), findsNothing);
    expect(find.text('Receipt'), findsOneWidget);
    expect(await binned(), 2);
    await tester.tap(find.text(l10n.libraryUndo));
    await tester.pumpAndSettle();
    expect(await binned(), 0);
    expect(find.text('Lease'), findsOneWidget);
  });

  testWidgets('opening a document and coming back keeps the order by name', (
    tester,
  ) async {
    await _three(tester, view: const LibraryView(order: LibraryOrder.title));
    final before = _order(tester);
    await tester.tap(find.text('Receipt'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_order(tester), before);
  });

  testWidgets('rows with check boxes fit at double text, right to left', (
    tester,
  ) async {
    final world = LibraryWorld();
    await world.add('A long title for a scanned tenancy agreement');
    await pumpLibrary(tester, world, stressed: true);
    expect(tester.takeException(), isNull);
  });
}
