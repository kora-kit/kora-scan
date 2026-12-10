import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

Future<void> _menu(WidgetTester tester, String title) async {
  await tester.longPress(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.libraryActionMore));
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _select(WidgetTester tester, List<String> titles) async {
  await tester.longPress(find.text(titles.first));
  await tester.pumpAndSettle();
  for (final title in titles.skip(1)) {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('the long-press menu holds every document tool', (tester) async {
    final world = LibraryWorld();
    await world.add('Lease', pages: 2);
    await pumpLibrary(tester, world);
    await _menu(tester, 'Lease');
    for (final label in [
      l10n.libraryShareExport,
      l10n.librarySign,
      l10n.libraryStamps,
      l10n.libraryMerge,
      l10n.librarySplit,
      l10n.libraryRedact,
      l10n.libraryWatermark,
      l10n.libraryPrint,
      l10n.libraryRename,
      l10n.libraryMove,
      l10n.libraryDelete,
    ]) {
      await _reveal(tester, find.text(label).last);
      expect(find.text(label), findsWidgets);
    }
    expect(find.text(l10n.librarySplitNeedsPages), findsNothing);
  });

  testWidgets('split stays listed with its reason for a one-page document', (
    tester,
  ) async {
    final world = LibraryWorld();
    await world.add('Receipt');
    await pumpLibrary(tester, world);
    await _menu(tester, 'Receipt');
    await _reveal(tester, find.text(l10n.librarySplit));
    expect(find.text(l10n.librarySplitNeedsPages), findsOneWidget);
  });

  testWidgets('a delete is confirmed, moves to Recently deleted and undoes', (
    tester,
  ) async {
    final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
    final made = await world.add('Tax return', folderId: taxesId);
    await pumpLibrary(tester, world);
    await _menu(tester, 'Tax return');
    await _reveal(tester, find.text(l10n.libraryDelete).last);
    await tester.tap(find.text(l10n.libraryDelete).last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDeleteOneTitle('Tax return')), findsOneWidget);
    await tester.tap(find.text(l10n.libraryDeleteConfirm).last);
    await tester.pumpAndSettle();
    expect(find.text('Tax return'), findsNothing);
    expect(world.trash.holds(made.id), isTrue);
    await tester.tap(find.text(l10n.libraryUndo));
    await tester.pumpAndSettle();
    expect(find.text('Tax return'), findsOneWidget);
    expect(world.folderOf(made.id), taxesId);
  });

  testWidgets('cancelling a delete keeps the document', (tester) async {
    final world = LibraryWorld();
    final made = await world.add('Lease');
    await pumpLibrary(tester, world);
    await _menu(tester, 'Lease');
    await _reveal(tester, find.text(l10n.libraryDelete).last);
    await tester.tap(find.text(l10n.libraryDelete).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryCancel).last);
    await tester.pumpAndSettle();
    expect(world.trash.holds(made.id), isFalse);
    expect(find.text('Lease'), findsOneWidget);
  });

  testWidgets(
    'several selected documents move together and Undo puts each back',
    (tester) async {
      final world = LibraryWorld(
        folders: [folder(taxesId, 'Taxes'), folder(homeId, 'Home')],
      );
      final loose = await world.add('Loose note');
      final taxed = await world.add('Tax return', folderId: taxesId);
      await pumpLibrary(tester, world);
      await _select(tester, ['Loose note', 'Tax return']);
      expect(find.text(l10n.librarySelectedCount(2)), findsOneWidget);
      await tester.tap(find.text(l10n.libraryActionMove));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      expect(world.folderOf(loose.id), homeId);
      expect(world.folderOf(taxed.id), homeId);
      expect(find.text(l10n.libraryMoved(2, 'Home')), findsOneWidget);
      await tester.tap(find.text(l10n.libraryUndo));
      await tester.pumpAndSettle();
      expect(world.folderOf(loose.id), isNull);
      expect(world.folderOf(taxed.id), taxesId);
    },
  );

  testWidgets('merge with nothing selected explains that two are needed', (
    tester,
  ) async {
    final world = LibraryWorld();
    await world.add('Lease');
    await pumpLibrary(tester, world);
    await _select(tester, ['Lease']);
    expect(find.text(l10n.libraryActionMerge), findsNothing);
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryActionMerge));
    await tester.pump();
    expect(find.text(l10n.libraryMergeNeedsTwo), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('select all picks every visible document and cancel ends it', (
    tester,
  ) async {
    final world = LibraryWorld();
    await world.add('Lease');
    await world.add('Receipt');
    await world.add('Letter');
    await pumpLibrary(tester, world);
    await _select(tester, ['Lease']);
    await tester.tap(find.bySemanticsLabel(l10n.librarySelectAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(3)), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.libraryCancelSelection));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(l10n.libraryScan), findsOneWidget);
  });
}
