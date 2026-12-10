import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/presentation/drag_host.dart';
import 'package:brick_scan/features/library/presentation/drop_bar.dart';
import 'package:brick_scan/features/library/presentation/drop_pills.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'library_harness.dart';

late ScanDocument _lease;
late ScanDocument _receipt;
late ScanDocument _letter;

Future<LibraryWorld> _three(
  WidgetTester tester, {
  bool stressed = false,
}) async {
  final world = LibraryWorld(folders: [folder(homeId, 'Home')]);
  _lease = await world.add('Lease');
  _receipt = await world.add('Receipt');
  _letter = await world.add('Letter');
  await pumpLibrary(tester, world, stressed: stressed);
  return world;
}

Future<void> _select(WidgetTester tester, List<String> titles) async {
  await tester.longPress(card(titles.first));
  await tester.pumpAndSettle();
  for (final title in titles.skip(1)) {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }
}

Future<TestGesture> _lift(WidgetTester tester, String title) async {
  final gesture = await tester.startGesture(tester.getCenter(card(title)));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  await gesture.moveBy(const Offset(0, 30));
  await tester.pumpAndSettle();
  return gesture;
}

Future<void> _dropOn(
  WidgetTester tester,
  TestGesture gesture,
  Finder target,
) async {
  await gesture.moveTo(tester.getCenter(target));
  await tester.pumpAndSettle();
  await gesture.up();
  await tester.pumpAndSettle();
}

Finder _dropPill(String name) =>
    find.descendant(of: find.byType(DropPills), matching: find.text(name));

Future<int> _binned(LibraryWorld world) async =>
    ((await world.trash.list()) as Ok<List<DeletedScan>, Object>).value.length;

void main() {
  testWidgets('two selected documents dragged onto a folder pill both move, '
      'and Undo puts them back', (tester) async {
    final world = await _three(tester);
    await _select(tester, ['Lease', 'Receipt']);
    final gesture = await _lift(tester, 'Lease');
    expect(
      find.descendant(
        of: find.byType(DragPreview),
        matching: find.text(l10n.libraryDragCount(2)),
      ),
      findsOneWidget,
    );
    await _dropOn(tester, gesture, _dropPill('Home'));
    expect(world.folderOf(_lease.id), homeId);
    expect(world.folderOf(_receipt.id), homeId);
    expect(world.folderOf(_letter.id), isNull);
    expect(find.text(l10n.libraryMoved(2, 'Home')), findsOneWidget);
    await tester.tap(find.text(l10n.libraryUndo));
    await tester.pumpAndSettle();
    expect(world.folderOf(_lease.id), isNull);
    expect(world.folderOf(_receipt.id), isNull);
  });

  testWidgets('the hovered folder says what letting go will do', (
    tester,
  ) async {
    await _three(tester);
    await _select(tester, ['Lease']);
    final gesture = await _lift(tester, 'Lease');
    expect(
      find.bySemanticsLabel(l10n.libraryDropReleaseFolder('Home')),
      findsNothing,
    );
    await gesture.moveTo(tester.getCenter(_dropPill('Home')));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(l10n.libraryDropReleaseFolder('Home')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.drive_file_move_rounded), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('dragging onto Delete asks first and then deletes', (
    tester,
  ) async {
    final world = await _three(tester);
    await _select(tester, ['Lease', 'Receipt']);
    final gesture = await _lift(tester, 'Receipt');
    await gesture.moveTo(tester.getCenter(find.text(l10n.libraryDropDelete)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDropReleaseDelete), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDeleteManyTitle(2)), findsOneWidget);
    expect(await _binned(world), 0);
    await tester.tap(find.text(l10n.libraryDeleteCount(2)));
    await tester.pumpAndSettle();
    expect(await _binned(world), 2);
    expect(find.text('Letter'), findsOneWidget);
    expect(find.text('Lease'), findsNothing);
  });

  testWidgets('letting go anywhere else changes nothing', (tester) async {
    final world = await _three(tester);
    await _select(tester, ['Lease', 'Receipt']);
    final gesture = await _lift(tester, 'Lease');
    expect(find.byType(LibraryDropBar), findsOneWidget);
    await _dropOn(tester, gesture, card('Letter'));
    expect(find.byType(LibraryDropBar), findsNothing);
    expect(find.byType(DragPreview), findsNothing);
    expect(world.folderOf(_lease.id), isNull);
    expect(world.folderOf(_receipt.id), isNull);
    expect(await _binned(world), 0);
    expect(find.text(l10n.librarySelectedCount(2)), findsOneWidget);
    expect(find.text(l10n.libraryActionMove), findsOneWidget);
  });

  testWidgets('holding and then moving one unselected document drags it', (
    tester,
  ) async {
    final world = await _three(tester);
    final gesture = await _lift(tester, 'Letter');
    expect(find.text(l10n.libraryDragCount(1)), findsOneWidget);
    await _dropOn(tester, gesture, _dropPill('Home'));
    expect(world.folderOf(_letter.id), homeId);
    expect(world.folderOf(_lease.id), isNull);
  });

  testWidgets('holding without moving still only selects', (tester) async {
    await _three(tester);
    await tester.longPress(card('Letter'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(1)), findsOneWidget);
    expect(find.byType(DragPreview), findsNothing);
    await tester.longPress(card('Letter'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(0)), findsOneWidget);
  });

  testWidgets('dropping on the new folder target names a folder and fills it', (
    tester,
  ) async {
    final world = await _three(tester);
    world.library.folders.add('memory-0');
    await _select(tester, ['Lease', 'Receipt']);
    final gesture = await _lift(tester, 'Lease');
    await _dropOn(tester, gesture, find.text(l10n.libraryDropNewFolder));
    await tester.enterText(find.byType(BrickInput), 'Flat');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryCreateFolder));
    await tester.pumpAndSettle();
    final folders =
        (await world.vault.listFolders()) as Ok<List<ScanFolder>, Object>;
    final flat = folders.value.singleWhere((made) => made.name == 'Flat');
    expect(world.folderOf(_lease.id), flat.id);
    expect(world.folderOf(_receipt.id), flat.id);
    expect(world.folderOf(_letter.id), isNull);
  });

  testWidgets('a folder that already holds everything dragged takes no drop', (
    tester,
  ) async {
    final world = LibraryWorld(folders: [folder(homeId, 'Home')]);
    final bill = await world.add('Bill', folderId: homeId);
    await pumpLibrary(tester, world);
    final gesture = await _lift(tester, 'Bill');
    await _dropOn(tester, gesture, _dropPill('Home'));
    expect(world.folderOf(bill.id), homeId);
    expect(find.text(l10n.libraryMoved(1, 'Home')), findsNothing);
  });

  testWidgets('a subfolder row takes a dropped document', (tester) async {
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
    final bill = await world.add('Water', folderId: homeId);
    await pumpLibrary(tester, world);
    await tester.tap(pill('Home'));
    await tester.pumpAndSettle();
    final gesture = await _lift(tester, 'Water');
    await gesture.moveTo(tester.getCenter(find.text('Bills')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDropReleaseFolder('Bills')), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(world.folderOf(bill.id), 'f-bills');
  });

  testWidgets('holding a drag near the bottom edge scrolls the list', (
    tester,
  ) async {
    final world = LibraryWorld(folders: [folder(homeId, 'Home')]);
    for (var i = 10; i < 40; i++) {
      await world.add('Scan $i');
    }
    await pumpLibrary(tester, world);
    final list = find.byType(CustomScrollView);
    final first = find.byType(BrickCard).first;
    final gesture = await tester.startGesture(tester.getCenter(first));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await gesture.moveTo(tester.getBottomLeft(list) + const Offset(100, -12));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)),
        )
        .position;
    expect(position.pixels, greaterThan(0));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a drag fits a narrow phone in the dark at double text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _three(tester, stressed: true);
    await _select(tester, ['Lease', 'Receipt']);
    final gesture = await _lift(tester, 'Lease');
    await gesture.moveTo(tester.getCenter(find.text(l10n.libraryDropDelete)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryDropReleaseDelete), findsOneWidget);
    expect(tester.takeException(), isNull);
    await gesture.moveTo(tester.getCenter(find.byType(CustomScrollView)));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
