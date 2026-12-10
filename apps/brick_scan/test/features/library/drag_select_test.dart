import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'library_harness.dart';

Future<List<String>> _selecting(
  WidgetTester tester, {
  LibraryView? view,
  int count = 4,
}) async {
  final world = LibraryWorld();
  if (view != null) world.preferences.view = view;
  for (var i = 1; i <= count; i++) {
    await world.add('Scan $i');
  }
  await pumpLibrary(tester, world);
  await tester.tap(find.byIcon(Icons.checklist_rounded));
  await tester.pumpAndSettle();
  final titles = [
    for (var i = 1; i <= count; i++)
      if (find.text('Scan $i').evaluate().isNotEmpty) 'Scan $i',
  ];
  int reading(String a, String b) {
    final first = tester.getTopLeft(find.text(a));
    final second = tester.getTopLeft(find.text(b));
    final rows = first.dy.compareTo(second.dy);
    return rows != 0 ? rows : first.dx.compareTo(second.dx);
  }

  return titles..sort(reading);
}

Offset _circle(WidgetTester tester, String title) => tester.getCenter(
  find.descendant(of: card(title), matching: find.byType(BrickCheckbox)),
);

bool _ticked(WidgetTester tester, String title) => tester
    .widget<BrickCheckbox>(
      find.descendant(of: card(title), matching: find.byType(BrickCheckbox)),
    )
    .value;

void main() {
  testWidgets('one stroke down the circles selects every row it passes', (
    tester,
  ) async {
    final shown = await _selecting(tester);
    final gesture = await tester.startGesture(_circle(tester, shown[0]));
    await tester.pump();
    await gesture.moveTo(_circle(tester, shown[1]));
    await tester.pump();
    await gesture.moveTo(_circle(tester, shown[2]));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(3)), findsOneWidget);
    expect(_ticked(tester, shown[3]), isFalse);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(3)), findsOneWidget);
  });

  testWidgets('a fast stroke that skips a row still selects it', (
    tester,
  ) async {
    final shown = await _selecting(tester);
    final gesture = await tester.startGesture(_circle(tester, shown[0]));
    await gesture.moveTo(_circle(tester, shown[3]));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(4)), findsOneWidget);
  });

  testWidgets('dragging back takes off what the stroke had added', (
    tester,
  ) async {
    final shown = await _selecting(tester);
    await tester.tap(find.text(shown[3]));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(_circle(tester, shown[0]));
    await gesture.moveTo(_circle(tester, shown[2]));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(4)), findsOneWidget);
    await gesture.moveTo(_circle(tester, shown[0]));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(2)), findsOneWidget);
    expect(_ticked(tester, shown[0]), isTrue);
    expect(_ticked(tester, shown[3]), isTrue);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a stroke that starts on a ticked circle clears as it goes', (
    tester,
  ) async {
    final shown = await _selecting(tester);
    await tester.tap(find.bySemanticsLabel(l10n.librarySelectAll));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(_circle(tester, shown[1]));
    await gesture.moveTo(_circle(tester, shown[2]));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(2)), findsOneWidget);
    expect(_ticked(tester, shown[0]), isTrue);
    expect(_ticked(tester, shown[1]), isFalse);
  });

  testWidgets('a stroke from a circle does not scroll the list away', (
    tester,
  ) async {
    final shown = await _selecting(tester, count: 30);
    final top = tester.getTopLeft(find.text(shown[0]));
    final gesture = await tester.startGesture(_circle(tester, shown[2]));
    await gesture.moveTo(_circle(tester, shown[0]));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text(shown[0])), top);
    expect(find.text(l10n.librarySelectedCount(3)), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a stroke held at the bottom edge scrolls and keeps selecting', (
    tester,
  ) async {
    final shown = await _selecting(tester, count: 30);
    final list = find.byType(CustomScrollView);
    final start = _circle(tester, shown[0]);
    final gesture = await tester.startGesture(start);
    await gesture.moveTo(Offset(start.dx, tester.getBottomLeft(list).dy - 12));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)),
        )
        .position;
    expect(position.pixels, greaterThan(0));
    for (var count = 0; count <= shown.length; count++) {
      expect(find.text(l10n.librarySelectedCount(count)), findsNothing);
    }
  });

  testWidgets('in the grid a stroke from a circle selects the tiles between', (
    tester,
  ) async {
    final shown = await _selecting(
      tester,
      view: const LibraryView(layout: LibraryLayout.grid),
      count: 6,
    );
    final gesture = await tester.startGesture(_circle(tester, shown[0]));
    await gesture.moveTo(tester.getCenter(card(shown[4])));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(5)), findsOneWidget);
    expect(_ticked(tester, shown[5]), isFalse);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('tapping a circle still ticks just that row', (tester) async {
    final shown = await _selecting(tester);
    await tester.tapAt(_circle(tester, shown[1]));
    await tester.pumpAndSettle();
    expect(find.text(l10n.librarySelectedCount(1)), findsOneWidget);
    expect(_ticked(tester, shown[1]), isTrue);
  });
}
