import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

const billsId = 'f-bills';
const gasId = 'f-gas';

ScanFolder inside(String id, String name, String parentId) => ScanFolder(
  id: id,
  name: name,
  createdAt: DateTime.utc(2026),
  parentId: parentId,
);

LibraryWorld nestedWorld() => LibraryWorld(
  folders: [
    folder(homeId, 'Home'),
    inside(billsId, 'Bills', homeId),
    inside(gasId, 'Gas', billsId),
  ],
);

Future<void> _open(WidgetTester tester, String name) async {
  await tester.tap(find.text(name).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('only top level folders are pills; a folder shows its own', (
    tester,
  ) async {
    await pumpLibrary(tester, nestedWorld());
    expect(pill('Home'), findsOneWidget);
    expect(pill('Bills'), findsNothing);
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Bills'), findsOneWidget);
    expect(find.text('Gas'), findsNothing);
    expect(find.text(l10n.libraryNewFolderInside('Home')), findsOneWidget);
  });

  testWidgets('a subfolder opens with its path and back returns a level', (
    tester,
  ) async {
    final world = nestedWorld();
    await world.add('Gas bill', folderId: gasId);
    await pumpLibrary(tester, world);
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySubfolderLabel('Bills', 1)), findsNothing);
    await _open(tester, 'Bills');
    await _open(tester, 'Gas');
    expect(find.text('Gas bill'), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.libraryOpenFolder('Bills')), findsOne);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Gas bill'), findsNothing);
    expect(find.text(l10n.libraryNewFolderInside('Bills')), findsOneWidget);
  });

  testWidgets('a folder counts the documents in the folders inside it', (
    tester,
  ) async {
    final world = nestedWorld();
    await world.add('Gas bill', folderId: gasId);
    await world.add('Water bill', folderId: billsId);
    await pumpLibrary(tester, world);
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDocumentCount(2)), findsWidgets);
  });

  testWidgets('a new folder made inside a folder appears among its rows', (
    tester,
  ) async {
    await pumpLibrary(tester, nestedWorld());
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    await _open(tester, l10n.libraryNewFolderInside('Home'));
    await tester.enterText(find.byType(BrickInput), 'Car');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryCreateFolder));
    await tester.pumpAndSettle();
    expect(find.text('Car'), findsOneWidget);
    expect(pill('Car'), findsNothing);
  });

  testWidgets('deleting a folder that holds folders offers to move all up', (
    tester,
  ) async {
    final world = nestedWorld();
    await pumpLibrary(tester, world);
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Bills'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryDeleteFolder));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDeleteFolderWithEverything), findsOneWidget);
    await tester.tap(find.text(l10n.libraryDeleteFolderMoveUp('Home')));
    await tester.pumpAndSettle();
    expect(find.text('Gas'), findsOneWidget);
    expect(find.text('Bills'), findsNothing);
  });

  testWidgets('documents can be moved into a folder several levels down', (
    tester,
  ) async {
    final world = nestedWorld();
    final made = await world.add('Loose');
    await pumpLibrary(tester, world);
    await tester.longPress(card('Loose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryActionMore));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.libraryMove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryMove));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.libraryShowInside('Home')));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.libraryShowInside('Bills')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gas'));
    await tester.pumpAndSettle();
    expect(world.folderOf(made.id), gasId);
    expect(find.text(l10n.libraryMoved(1, 'Gas')), findsOneWidget);
  });

  testWidgets('a folder cannot be moved into a folder inside it', (
    tester,
  ) async {
    final world = nestedWorld();
    await pumpLibrary(tester, world);
    await tester.longPress(pill('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryMoveFolder));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryCannotGoInside), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    final folders = await world.vault.listFolders();
    final home = (folders as Ok<List<ScanFolder>, Object>).value.firstWhere(
      (f) => f.id == homeId,
    );
    expect(home.parentId, isNull);
    expect(find.text(l10n.libraryMoveFolderTitle('Home')), findsOneWidget);
  });

  testWidgets('a moved folder can be put back with undo', (tester) async {
    final world = nestedWorld();
    await pumpLibrary(tester, world);
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Bills'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryMoveFolder));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryTopLevel));
    await tester.pumpAndSettle();
    expect(pill('Bills'), findsOneWidget);
    expect(
      find.text(l10n.libraryFolderMoved('Bills', l10n.libraryTopLevel)),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.libraryUndo));
    await tester.pumpAndSettle();
    expect(pill('Bills'), findsNothing);
  });
}
