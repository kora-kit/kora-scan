import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/library/presentation/sort_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

void main() {
  testWidgets('choosing title order sorts A to Z, drops months and is kept', (
    tester,
  ) async {
    final world = LibraryWorld();
    await world.add('Zoning letter');
    await world.add('Attic plans');
    await pumpLibrary(tester, world);
    await tester.tap(
      find.bySemanticsLabel(
        l10n.librarySortButton(l10n.libraryOrderName(LibraryOrder.changed)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryOrderTitle));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(world.preferences.view.order, LibraryOrder.title);
    expect(world.preferences.view.ascending, isTrue);
    expect(
      tester.getTopLeft(find.text('Attic plans')).dy,
      lessThan(tester.getTopLeft(find.text('Zoning letter')).dy),
    );
  });

  testWidgets('a kept view is applied on the next launch', (tester) async {
    final world = LibraryWorld();
    world.preferences.view = const LibraryView(
      order: LibraryOrder.title,
      ascending: false,
    );
    await world.add('Attic plans');
    await world.add('Zoning letter');
    await pumpLibrary(tester, world);
    expect(
      tester.getTopLeft(find.text('Zoning letter')).dy,
      lessThan(tester.getTopLeft(find.text('Attic plans')).dy),
    );
  });
}
