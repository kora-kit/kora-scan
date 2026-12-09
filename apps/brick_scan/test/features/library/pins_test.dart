import 'dart:ui';

import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

Future<void> _choose(WidgetTester tester, String title, String tool) async {
  await tester.longPress(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.libraryActionMore));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(tool).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(tool).last);
  await tester.pumpAndSettle();
}

double _top(WidgetTester tester, String title) =>
    tester.getTopLeft(card(title)).dy;

void main() {
  testWidgets('a pinned document leads the list with a mark and can undo', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final world = LibraryWorld();
    final lease = await world.add('Lease');
    await world.add('Receipt');
    await pumpLibrary(tester, world);
    await _choose(tester, 'Lease', l10n.libraryPin);
    expect(world.documents.documentById(lease.id)?.pinnedAt, isNotNull);
    expect(find.text(l10n.libraryPinned), findsWidgets);
    expect(_top(tester, 'Lease'), lessThan(_top(tester, 'Receipt')));
    expect(
      find.descendant(of: card('Lease'), matching: find.byType(BrickBadge)),
      findsWidgets,
    );
    expect(find.text(l10n.libraryPinnedNotice(1)), findsOneWidget);
    await tester.tap(find.text(l10n.libraryUndo));
    await tester.pumpAndSettle();
    expect(world.documents.documentById(lease.id)?.pinnedAt, isNull);
  });

  testWidgets('the menu of a pinned document offers unpin', (tester) async {
    final world = LibraryWorld();
    final lease = await world.add('Lease');
    await world.library.pinDocuments([lease.id], pinned: true);
    await pumpLibrary(tester, world);
    await _choose(tester, 'Lease', l10n.libraryUnpin);
    expect(world.documents.documentById(lease.id)?.pinnedAt, isNull);
    expect(find.text(l10n.libraryUnpinnedNotice(1)), findsOneWidget);
  });

  testWidgets('several selected documents are pinned together', (tester) async {
    final world = LibraryWorld();
    final a = await world.add('Lease');
    final b = await world.add('Receipt');
    await pumpLibrary(tester, world);
    await tester.longPress(find.text('Lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Receipt'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.libraryPinCount(2)));
    await tester.pumpAndSettle();
    expect(world.documents.documentById(a.id)?.pinnedAt, isNotNull);
    expect(world.documents.documentById(b.id)?.pinnedAt, isNotNull);
    expect(find.text(l10n.libraryPinnedNotice(2)), findsOneWidget);
  });

  testWidgets('a notice can be swiped away, leaves by itself after a while, '
      'and changes nothing when it goes', (tester) async {
    final world = LibraryWorld();
    final a = await world.add('Lease');
    final b = await world.add('Receipt');
    await pumpLibrary(tester, world);
    Future<void> pinBoth() async {
      await tester.longPress(find.text('Lease'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Receipt'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(l10n.libraryPinCount(2)).first);
      await tester.pumpAndSettle();
    }

    await pinBoth();
    final notice = find.text(l10n.libraryPinnedNotice(2));
    expect(notice, findsOneWidget);
    await tester.drag(notice, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(notice, findsNothing);
    expect(world.documents.documentById(a.id)?.pinnedAt, isNotNull);
    await tester.longPress(find.text('Lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Receipt'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.libraryUnpinCount(2)).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryUnpinnedNotice(2)), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryUnpinnedNotice(2)), findsNothing);
    expect(world.documents.documentById(b.id)?.pinnedAt, isNull);
  });
}
