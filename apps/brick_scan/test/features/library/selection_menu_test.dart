import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'library_harness.dart';

late ScanDocument _lease;
late ScanDocument _receipt;

Future<LibraryWorld> _two(WidgetTester tester, {bool stressed = false}) async {
  final world = LibraryWorld(folders: [folder(homeId, 'Home')]);
  _lease = await world.add('Lease', pages: 2);
  _receipt = await world.add('Receipt', pages: 3);
  await world.add('Letter');
  await pumpLibrary(tester, world, stressed: stressed);
  await tester.longPress(card('Lease'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Receipt'));
  await tester.pumpAndSettle();
  return world;
}

Future<void> _more(WidgetTester tester) async {
  await tester.tap(find.text(l10n.libraryActionMore));
  await tester.pumpAndSettle();
}

Finder _row(String label) => find.descendant(
  of: find.byType(BrickBottomSheet),
  matching: find.text(label),
);

Future<void> _briefly(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _pick(
  WidgetTester tester,
  String label, {
  bool settle = true,
}) async {
  await tester.ensureVisible(_row(label));
  await tester.pumpAndSettle();
  await tester.tap(_row(label));
  await (settle ? tester.pumpAndSettle() : _briefly(tester));
}

List<String> _shownFirst(WidgetTester tester, List<String> titles) =>
    [...titles]..sort(
      (a, b) => tester
          .getTopLeft(find.text(a))
          .dy
          .compareTo(tester.getTopLeft(find.text(b)).dy),
    );

void main() {
  testWidgets('More for two documents lists what can be done with both', (
    tester,
  ) async {
    await _two(tester);
    await _more(tester);
    for (final label in [
      l10n.selectionShareTogether,
      l10n.selectionPrintAll,
      l10n.selectionPhotos,
      l10n.selectionMergeInto,
      l10n.libraryMove,
      l10n.libraryPin,
      l10n.librarySelectAll,
      l10n.libraryDeleteCount(2),
    ]) {
      expect(_row(label), findsOneWidget);
    }
    expect(_row(l10n.libraryRename), findsNothing);
  });

  testWidgets('More shares both documents together', (tester) async {
    await _two(tester);
    await _more(tester);
    await _pick(tester, l10n.selectionShareTogether);
    expect(find.byType(ExportSheet), findsOneWidget);
    expect(find.text(l10n.exportDocumentsTitle(2)), findsOneWidget);
  });

  testWidgets('More merges both documents into one', (tester) async {
    await _two(tester);
    final order = _shownFirst(tester, ['Lease', 'Receipt']);
    final ids = {'Lease': _lease.id, 'Receipt': _receipt.id};
    await _more(tester);
    await _pick(tester, l10n.selectionMergeInto);
    expect(
      find.text('merge-${[for (final title in order) ids[title]].join(',')}'),
      findsOneWidget,
    );
  });

  testWidgets('More prints both documents in the order shown', (tester) async {
    final world = await _two(tester);
    final order = _shownFirst(tester, ['Lease', 'Receipt']);
    await _more(tester);
    await _pick(tester, l10n.selectionPrintAll, settle: false);
    expect([for (final job in world.printer.printed) job.name], order);
    expect(find.text(l10n.printManySent(2, 2)), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('printing stops with its reason when no printer can be used', (
    tester,
  ) async {
    final world = await _two(tester);
    world.printer.answer = PrintHandOff.unavailable;
    await _more(tester);
    await _pick(tester, l10n.selectionPrintAll);
    expect(find.text(l10n.printUnavailable), findsOneWidget);
    expect(world.printer.printed, hasLength(1));
    expect(find.text(l10n.printManySent(1, 2)), findsNothing);
  });

  testWidgets('More adds the pages of both documents to Photos', (
    tester,
  ) async {
    final world = await _two(tester);
    await _more(tester);
    await _pick(tester, l10n.selectionPhotos);
    await tester.tap(find.text(l10n.photoSaveAction));
    await _briefly(tester);
    expect(
      {for (final export in world.exports.imageExports) export.documentId},
      {_lease.id, _receipt.id},
    );
    expect(world.photos.saved, hasLength(4));
    expect(find.text(l10n.pagesToPhotosSaved(4)), findsOneWidget);
    expect(world.exportTarget.released, hasLength(2));
    await tester.pumpAndSettle();
  });

  testWidgets('Photos says why when permission is refused', (tester) async {
    final world = await _two(tester);
    world.photos
      ..granted = false
      ..grants = false;
    await _more(tester);
    await _pick(tester, l10n.selectionPhotos);
    await tester.tap(find.text(l10n.photoSaveAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.photoSaveExplainContinue));
    await tester.pumpAndSettle();
    expect(find.text(l10n.photoSaveDenied), findsOneWidget);
    expect(world.photos.saved, isEmpty);
  });

  testWidgets('More moves both documents to a folder', (tester) async {
    final world = await _two(tester);
    await _more(tester);
    await _pick(tester, l10n.libraryMove);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(world.folderOf(_lease.id), homeId);
    expect(world.folderOf(_receipt.id), homeId);
  });

  testWidgets('More pins both documents', (tester) async {
    final world = await _two(tester);
    await _more(tester);
    await _pick(tester, l10n.libraryPin);
    expect(world.documents.documentById(_lease.id)?.pinnedAt, isNotNull);
    expect(world.documents.documentById(_receipt.id)?.pinnedAt, isNotNull);
  });

  testWidgets('More selects everything, then offers to select nothing', (
    tester,
  ) async {
    await _two(tester);
    await _more(tester);
    await _pick(tester, l10n.librarySelectAll);
    expect(find.text(l10n.librarySelectedCount(3)), findsOneWidget);
    await _more(tester);
    await _pick(tester, l10n.librarySelectNone);
    expect(find.text(l10n.librarySelectedCount(0)), findsOneWidget);
  });

  testWidgets('More deletes both documents after asking', (tester) async {
    final world = await _two(tester);
    await _more(tester);
    await _pick(tester, l10n.libraryDeleteCount(2));
    expect(find.text(l10n.libraryDeleteManyTitle(2)), findsOneWidget);
    await tester.tap(find.text(l10n.libraryDeleteCount(2)).last);
    await tester.pumpAndSettle();
    final binned = (await world.trash.list()) as Ok<List<DeletedScan>, Object>;
    expect(binned.value, hasLength(2));
    expect(find.text('Letter'), findsOneWidget);
    expect(find.text('Lease'), findsNothing);
  });

  testWidgets('the menu for several fits in the dark at double text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _two(tester, stressed: true);
    await _more(tester);
    expect(find.text(l10n.selectionMergeInto), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.merge_type_rounded), findsWidgets);
  });
}
