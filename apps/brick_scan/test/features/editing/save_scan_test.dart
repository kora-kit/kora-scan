import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/combine/presentation/split_controller.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/page_card.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/presentation/compare_button.dart';
import 'package:brick_scan/features/editing/presentation/review_pages.dart';
import 'package:brick_scan/features/editing/presentation/save_scans_screen.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

Future<void> _open(
  WidgetTester tester,
  SaveWorld world,
  String id, {
  bool stressed = false,
}) => pumpEditing(
  tester,
  world.documents,
  AppRoutes.reviewLocation(id, fresh: true),
  world: world,
  stressed: stressed,
);

Future<void> _tapChip(WidgetTester tester, String label) async {
  final chip = find.bySemanticsLabel(label);
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

Future<String> _card(SaveWorld world) async {
  final id = await scanOf(world.documents, 1);
  world.documents.makeCard(
    id,
    const PageCard(
      paper: PageSize.a4,
      back: CardBack(width: 800, height: 500, corners: null),
    ),
  );
  return id;
}

void main() {
  testWidgets('the save step shows the name, folder, format and pages', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 2);
    await _open(tester, world, id);
    expect(find.text('Lease'), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.documentToolRename), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.saveScanFolderChip(l10n.libraryNoFolder)),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(l10n.saveScanFormatChip(l10n.saveScanFormatPdf)),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(l10n.saveScanAddPages), findsOneWidget);
    expect(find.text(l10n.editingTurnRight), findsOneWidget);
    expect(find.text(l10n.editingSave), findsOneWidget);
    expect(find.text(l10n.reviewPageOf(2, 2)), findsOneWidget);
    expect(find.textContaining(l10n.saveScanLayoutTitle), findsNothing);
  });

  testWidgets('renaming from the pencil and saving stores the new title', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 1);
    await _open(tester, world, id);
    await tester.tap(find.bySemanticsLabel(l10n.documentToolRename));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.selection.extentOffset, 'Lease'.length);
    expect(field.controller?.selection.baseOffset, 0);
    await tester.enterText(find.byType(TextField), 'Rent contract');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.documentRenameSave).last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await letToastGo(tester);
    expect(find.text('Rent contract'), findsOneWidget);
    await tester.tap(find.text(l10n.editingSave));
    await tester.pumpAndSettle();
    expect(world.documents.documentById(id)?.title, 'Rent contract');
    expect(find.text(l10n.editingSave), findsNothing);
  });

  testWidgets('the arrows step through the pages and stop at the ends', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 2);
    await _open(tester, world, id);
    final previous = find.widgetWithIcon(
      BrickIconButton,
      Icons.chevron_left_rounded,
    );
    final next = find.widgetWithIcon(
      BrickIconButton,
      Icons.chevron_right_rounded,
    );
    expect(tester.widget<BrickIconButton>(next).onPressed, isNull);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text(l10n.reviewPageOf(1, 2)), findsOneWidget);
    expect(tester.widget<BrickIconButton>(previous).onPressed, isNull);
  });

  testWidgets('a page is removed from its corner once confirmed', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 2);
    await _open(tester, world, id);
    expect(find.bySemanticsLabel(l10n.saveScanRemovePage(2)), findsWidgets);
    await tester.tap(
      find.widgetWithIcon(BrickIconButton, Icons.delete_outline_rounded),
    );
    await tester.pumpAndSettle();
    await tapText(tester, l10n.editingDeletePages(1));
    expect((await detailOf(world.documents, id)).pages, hasLength(1));
    expect(find.bySemanticsLabel(l10n.saveScanRemovePage(1)), findsNothing);
    await letToastGo(tester);
  });

  testWidgets('compare shows the page without its look until tapped again', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 1);
    await _open(tester, world, id);
    final button = find.byType(CompareButton);
    expect(find.text(l10n.saveScanCompare), findsNothing);
    expect(find.bySemanticsLabel(l10n.saveScanCompare), findsOneWidget);
    expect(tester.widget<ReviewPaper>(find.byType(ReviewPaper)).plain, isFalse);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(tester.widget<ReviewPaper>(find.byType(ReviewPaper)).plain, isTrue);
    expect(world.documents.previews.last.look, PageLook.original);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(tester.widget<ReviewPaper>(find.byType(ReviewPaper)).plain, isFalse);
  });

  testWidgets('holding compare shows the picture without its look and '
      'letting go brings the look back', (tester) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 1);
    await _open(tester, world, id);
    final shown = find.descendant(
      of: find.byType(ReviewPaper),
      matching: find.byType(DecoratedBox),
    );
    final before = tester.widget<DecoratedBox>(shown.first).key;
    expect(world.documents.previews, isEmpty);
    final hold = await tester.startGesture(
      tester.getCenter(find.byType(CompareButton)),
    );
    await tester.pump(kLongPressTimeout * 2);
    await tester.pumpAndSettle();
    expect(tester.widget<DecoratedBox>(shown.first).key, isNot(before));
    expect(world.documents.previews.single.look, PageLook.original);
    await hold.up();
    await tester.pumpAndSettle();
    expect(tester.widget<DecoratedBox>(shown.first).key, before);
    expect(tester.widget<ReviewPaper>(find.byType(ReviewPaper)).plain, isFalse);
  });

  testWidgets('choosing a folder moves the scan there', (tester) async {
    final world = SaveWorld(
      folders: [
        ScanFolder(id: 'f-home', name: 'Home', createdAt: DateTime.utc(2026)),
      ],
    );
    final id = await scanOf(world.documents, 1);
    await _open(tester, world, id);
    await _tapChip(tester, l10n.saveScanFolderChip(l10n.libraryNoFolder));
    expect(find.text(l10n.saveScanFolderTitle), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(world.documents.documentById(id)?.folderId, 'f-home');
    expect(
      find.bySemanticsLabel(l10n.saveScanFolderChip('Home')),
      findsOneWidget,
    );
  });

  testWidgets('the chosen format becomes the default for sharing', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 1);
    await _open(tester, world, id);
    await _tapChip(tester, l10n.saveScanFormatChip(l10n.saveScanFormatPdf));
    expect(find.text(l10n.saveScanFormatPdfSides), findsNothing);
    await tapText(tester, l10n.saveScanFormatPictures);
    expect(
      find.bySemanticsLabel(
        l10n.saveScanFormatChip(l10n.saveScanFormatPictures),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.editingSave));
    await tester.pumpAndSettle();
    expect(world.exports.remembered?.format, ExportFormat.images);
    expect(world.documents.documentById(id), isNotNull);
  });

  testWidgets('an ID copy kept as a PDF with each side as a page has two', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await _card(world);
    await _open(tester, world, id);
    await _tapChip(tester, l10n.saveScanFormatChip(l10n.saveScanFormatPdf));
    await tapText(tester, l10n.saveScanFormatPdfSides);
    expect((await detailOf(world.documents, id)).pages, hasLength(2));
    expect(
      find.bySemanticsLabel(
        l10n.saveScanFormatChip(l10n.saveScanFormatPdfSides),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.editingSave));
    await tester.pumpAndSettle();
    expect(world.exports.remembered?.format, ExportFormat.pdf);
  });

  testWidgets('discarding leaves nothing in the library or the bin', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 2);
    await _open(tester, world, id);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.editingDiscardPages(2));
    expect(world.documents.documentById(id), isNull);
    expect(world.trash.holds(id), isFalse);
    expect(find.text(l10n.editingSave), findsNothing);
  });

  testWidgets('the card layout switches between one sheet and two pages', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await _card(world);
    await _open(tester, world, id);
    await _tapChip(tester, l10n.saveScanLayoutChip(l10n.saveScanLayoutSheet));
    await tapText(tester, l10n.saveScanLayoutSides);
    expect((await detailOf(world.documents, id)).pages, hasLength(2));
    expect(world.settings.settings.cardLayout, CardLayout.sidePerPage);
    expect(
      find.bySemanticsLabel(l10n.saveScanLayoutChip(l10n.saveScanLayoutSides)),
      findsOneWidget,
    );
    await _tapChip(tester, l10n.saveScanLayoutChip(l10n.saveScanLayoutSides));
    await tapText(tester, l10n.saveScanLayoutSheet);
    final pages = (await detailOf(world.documents, id)).pages;
    expect(pages, hasLength(1));
    expect(pages.single.card?.back, isNotNull);
    expect(world.settings.settings.cardLayout, CardLayout.oneSheet);
  });

  testWidgets('add pages returns to the camera for this document', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await scanOf(world.documents, 1);
    await _open(tester, world, id);
    await _tapChip(tester, l10n.saveScanAddPages);
    expect(find.text('capture-$id'), findsOneWidget);
  });

  testWidgets('a scan of several pages offers to save each page as its own '
      'document, a single page does not', (tester) async {
    final world = SaveWorld();
    final single = await scanOf(world.documents, 1);
    await _open(tester, world, single);
    expect(find.bySemanticsLabel(l10n.saveScanEachPage), findsNothing);
    final several = await scanOf(world.documents, 3);
    await _open(tester, world, several);
    await _tapChip(tester, l10n.saveScanEachPage);
    expect(find.text('split-$splitEveryPage'), findsOneWidget);
  });

  testWidgets('the split step opened for every page starts on one document '
      'per page', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final every = container.read(splitControllerProvider('d', splitEveryPage));
    expect(every.mode, SplitMode.each);
    expect(
      container.read(splitControllerProvider('d', '')).mode,
      isNot(SplitMode.each),
    );
  });

  testWidgets('the save step fits at double text size, right to left, dark', (
    tester,
  ) async {
    final world = SaveWorld();
    final id = await _card(world);
    await _open(tester, world, id, stressed: true);
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.editingSave), findsOneWidget);
  });

  group('several documents', () {
    Future<List<String>> pump(
      WidgetTester tester,
      SaveWorld world, {
      bool stressed = false,
    }) async {
      final ids = [
        await scanOf(world.documents, 1),
        await scanOf(world.documents, 2),
      ];
      await pumpEditing(
        tester,
        world.documents,
        AppRoutes.saveScansLocation(ids),
        world: world,
        stressed: stressed,
      );
      return ids;
    }

    testWidgets('each document shows as a thumbnail and Save keeps them all', (
      tester,
    ) async {
      final world = SaveWorld();
      final ids = await pump(tester, world);
      expect(find.byType(BrickMediaTile), findsNWidgets(2));
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text(l10n.editingSave));
      await tester.pumpAndSettle();
      expect(world.documents.documentById(ids[0]), isNotNull);
      expect(world.documents.documentById(ids[1]), isNotNull);
      expect(find.byType(SaveScansScreen), findsNothing);
    });

    testWidgets('discard removes every document for good', (tester) async {
      final world = SaveWorld();
      final ids = await pump(tester, world);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(l10n.saveScanDiscardTitle), findsOneWidget);
      await tapText(tester, l10n.saveScanDiscardAll(2));
      for (final id in ids) {
        expect(world.documents.documentById(id), isNull);
        expect(world.trash.holds(id), isFalse);
      }
      expect(find.byType(SaveScansScreen), findsNothing);
    });

    testWidgets('keeping on editing discards nothing', (tester) async {
      final world = SaveWorld();
      final ids = await pump(tester, world);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      await tapText(tester, l10n.editingKeepEditing);
      expect(find.byType(SaveScansScreen), findsOneWidget);
      expect(world.documents.documentById(ids.first), isNotNull);
    });

    testWidgets('a missing document is a typed failure with a retry', (
      tester,
    ) async {
      final world = SaveWorld();
      await pumpEditing(
        tester,
        world.documents,
        AppRoutes.saveScansLocation(['gone-1', 'gone-2']),
        world: world,
      );
      expect(find.text(l10n.vaultRetry), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('the list fits at double text size, right to left, dark', (
      tester,
    ) async {
      final world = SaveWorld();
      await pump(tester, world, stressed: true);
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.saveScanTitle), findsOneWidget);
    });
  });

  test('a card layout is read from the pages', () async {
    final world = SaveWorld();
    final id = await _card(world);
    expect(
      cardLayoutOf((await detailOf(world.documents, id)).pages),
      CardLayout.oneSheet,
    );
    final sides = await world.documents.setCardLayout(
      id,
      CardLayout.sidePerPage,
      paper: PageSize.a4,
    );
    expect(
      cardLayoutOf((sides as Ok<List<ScanPage>, Object>).value),
      CardLayout.sidePerPage,
    );
    final plain = await scanOf(world.documents, 2);
    expect(
      cardLayoutOf((await detailOf(world.documents, plain)).pages),
      isNull,
    );
    expect(
      await world.documents.setCardLayout(
        plain,
        CardLayout.sidePerPage,
        paper: PageSize.a4,
      ),
      isA<Err<Object, Object>>(),
    );
  });
}
