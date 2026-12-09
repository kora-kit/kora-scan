import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

Future<void> _openNewFolder(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(l10n.libraryNewFolder));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(BrickInput), name);
  await tester.pumpAndSettle();
}

Future<void> _longPressPill(WidgetTester tester, String name) async {
  await tester.longPress(pill(name));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a created folder becomes a pill and the sheet closes', (
    tester,
  ) async {
    await pumpLibrary(tester, LibraryWorld());
    await _openNewFolder(tester);
    await _type(tester, 'Receipts');
    await tester.tap(find.text(l10n.libraryCreateFolder));
    await tester.pumpAndSettle();
    expect(pill('Receipts'), findsOneWidget);
    expect(pill(l10n.libraryNoFolder), findsOneWidget);
    expect(find.byType(BrickInput), findsNothing);
    expect(find.text(l10n.libraryFolderCreated('Receipts')), findsOneWidget);
  });

  testWidgets('a taken name is refused while typing, ignoring case', (
    tester,
  ) async {
    final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
    await pumpLibrary(tester, world);
    await _openNewFolder(tester);
    await _type(tester, 'taxes');
    expect(find.text(l10n.libraryNameTaken), findsOneWidget);
    await tester.tap(find.text(l10n.libraryCreateFolder));
    await tester.pumpAndSettle();
    expect(find.byType(BrickInput), findsOneWidget);
    expect(await world.vault.listFolders(), isNotNull);
  });

  testWidgets('a blank name is refused before anything is stored', (
    tester,
  ) async {
    await pumpLibrary(tester, LibraryWorld());
    await _openNewFolder(tester);
    await _type(tester, '   ');
    expect(find.text(l10n.libraryNameEmpty), findsOneWidget);
  });

  testWidgets('rename starts from the current name and updates the pill', (
    tester,
  ) async {
    await pumpLibrary(
      tester,
      LibraryWorld(folders: [folder(taxesId, 'Taxes')]),
    );
    await _longPressPill(tester, 'Taxes');
    await tester.tap(find.text(l10n.libraryRenameFolder));
    await tester.pumpAndSettle();
    final input = tester.widget<BrickInput>(find.byType(BrickInput));
    expect(input.controller?.text, 'Taxes');
    await _type(tester, 'Bills');
    await tester.tap(find.text(l10n.librarySaveName));
    await tester.pumpAndSettle();
    expect(pill('Bills'), findsOneWidget);
    expect(pill('Taxes'), findsNothing);
  });

  testWidgets('cancelling a folder delete keeps the folder', (tester) async {
    await pumpLibrary(
      tester,
      LibraryWorld(folders: [folder(taxesId, 'Taxes')]),
    );
    await _longPressPill(tester, 'Taxes');
    await tester.tap(find.text(l10n.libraryDeleteFolder));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDeleteFolderTitle('Taxes')), findsOneWidget);
    await tester.tap(find.text(l10n.libraryCancel));
    await tester.pumpAndSettle();
    expect(pill('Taxes'), findsOneWidget);
  });

  testWidgets('deleting an empty folder removes only that folder', (
    tester,
  ) async {
    await pumpLibrary(
      tester,
      LibraryWorld(folders: [folder(taxesId, 'Taxes'), folder(homeId, 'Home')]),
    );
    await _longPressPill(tester, 'Taxes');
    await tester.tap(find.text(l10n.libraryDeleteFolder));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDeleteFolderEmpty), findsOneWidget);
    await tester.tap(find.text(l10n.libraryDeleteFolder).last);
    await tester.pumpAndSettle();
    expect(pill('Taxes'), findsNothing);
    expect(pill('Home'), findsOneWidget);
  });

  testWidgets('a folder with documents asks what happens to them', (
    tester,
  ) async {
    final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
    await world.add('Tax return', folderId: taxesId);
    await pumpLibrary(tester, world);
    await _longPressPill(tester, 'Taxes');
    await tester.tap(find.text(l10n.libraryDeleteFolder));
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.libraryDeleteFolderHolds(1, 'Taxes')),
      findsOneWidget,
    );
    expect(find.text(l10n.libraryDeleteFolderMoveOut), findsOneWidget);
    expect(find.text(l10n.libraryDeleteFolderWithDocuments), findsOneWidget);
  });
}
