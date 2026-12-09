import 'dart:async';

import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/look_adjust_slider.dart';
import 'package:brick_scan/features/editing/presentation/look_preset_row.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

Future<(String, String)> _openEditor(
  WidgetTester tester,
  MemoryDocumentRepository repository, {
  int pages = 2,
  bool stressed = false,
  bool settle = true,
}) async {
  final id = await scanOf(repository, pages);
  final page = (await detailOf(repository, id)).pages.first;
  await pumpEditing(
    tester,
    repository,
    AppRoutes.lookPath(id, page.id),
    stressed: stressed,
    settle: settle,
  );
  return (id, page.id);
}

double _shown(WidgetTester tester, Finder inside) {
  final chrome = find.ancestor(of: inside, matching: find.byType(LookChrome));
  final fade = find.descendant(
    of: chrome.first,
    matching: find.byType(FadeTransition),
  );
  return tester.widget<FadeTransition>(fade.first).opacity.value;
}

Finder _page(PageLook look, {int brightness = 0, int contrast = 0}) =>
    find.bySemanticsLabel(
      l10n.lookEditorPage(1, l10n.pageLook(look), brightness, contrast),
    );

List<Object?> _undo(WidgetTester tester, String id) =>
    ProviderScope.containerOf(tester.element(find.byType(BrickScaffold).first))
        .read(editHistoryProvider(id))
        .undo;

void main() {
  testWidgets('the preset row shows every look with the look of the page '
      'marked', (tester) async {
    final repository = MemoryDocumentRepository();
    await _openEditor(tester, repository);
    for (final look in PageLook.values) {
      final tile = find.widgetWithText(LookPresetTile, l10n.pageLook(look));
      expect(tile, findsOneWidget);
      expect(
        tester.widget<LookPresetTile>(tile).selected,
        look == PageLook.cleanColour,
      );
      expect(
        find.descendant(of: tile, matching: find.byType(Image)),
        findsOneWidget,
      );
    }
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(l10n.pageLook(PageLook.cleanColour)),
      ),
      isSemantics(isChecked: true, isButton: true),
    );
    expect(_page(PageLook.cleanColour), findsOneWidget);
  });

  testWidgets('tapping a look shows it on the page at once and saves nothing '
      'until done', (tester) async {
    final repository = MemoryDocumentRepository();
    final (id, _) = await _openEditor(tester, repository);
    await tapText(tester, l10n.pageLook(PageLook.blackWhite));
    expect(_page(PageLook.blackWhite), findsOneWidget);
    expect(find.byType(ColorFiltered), findsOneWidget);
    expect(
      (await detailOf(repository, id)).pages.first.look,
      PageLook.cleanColour,
    );
    await tapText(tester, l10n.editingDone);
    expect(
      (await detailOf(repository, id)).pages.first.look,
      PageLook.blackWhite,
    );
    expect(find.byType(LookPresetTile), findsNothing);
  });

  testWidgets('while a slider is dragged the page follows it and everything '
      'but that slider is hidden, and it all returns on release', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final (id, _) = await _openEditor(tester, repository);
    final brightness = find.byType(Slider).first;
    final contrast = find.byType(Slider).last;
    final others = [
      find.text(l10n.editingDone),
      find.byType(LookPresetTile).first,
      find.text(l10n.adjustLookEveryPage),
      find.bySemanticsLabel(l10n.adjustResetBrightness),
      contrast,
    ];
    for (final other in others) {
      expect(_shown(tester, other), 1);
    }
    final rested = tester.getRect(find.byType(Image).first);
    final gesture = await tester.startGesture(tester.getCenter(brightness));
    await gesture.moveBy(const Offset(40, 0));
    await gesture.moveBy(const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(_page(PageLook.cleanColour), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp(l10n.adjustBrightness.toLowerCase())),
      findsWidgets,
    );
    expect(_shown(tester, brightness), 1);
    for (final other in others) {
      expect(_shown(tester, other), 0);
    }
    final held = tester.getRect(find.byType(Image).first);
    expect(held.height, greaterThan(rested.height));
    expect((await detailOf(repository, id)).pages.first.brightness, 0);
    expect(_undo(tester, id), isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    for (final other in [...others, brightness]) {
      expect(_shown(tester, other), 1);
    }
    expect(tester.getRect(find.byType(Image).first), rested);
    expect((await detailOf(repository, id)).pages.first.brightness, 0);
    expect(_undo(tester, id), isEmpty);
  });

  testWidgets('done records one edit for look, brightness and contrast '
      'together', (tester) async {
    final repository = MemoryDocumentRepository();
    final (id, _) = await _openEditor(tester, repository);
    await tapText(tester, l10n.pageLook(PageLook.greyscale));
    await tester.drag(find.byType(Slider).first, const Offset(80, 0));
    await tester.drag(find.byType(Slider).last, const Offset(-80, 0));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.editingDone);
    final saved = (await detailOf(repository, id)).pages.first;
    expect(saved.look, PageLook.greyscale);
    expect(saved.brightness, greaterThan(0));
    expect(saved.contrast, lessThan(0));
    expect(_undo(tester, id), hasLength(1));
  });

  testWidgets('cancel after a change asks first, and discarding records '
      'nothing', (tester) async {
    final repository = MemoryDocumentRepository();
    final (id, _) = await _openEditor(tester, repository);
    await tapText(tester, l10n.pageLook(PageLook.original));
    await tester.tap(find.bySemanticsLabel(l10n.editingCancel));
    await tester.pumpAndSettle();
    expect(find.text(l10n.editingDiscardTitle), findsOneWidget);
    await tapText(tester, l10n.editingKeepEditing);
    expect(find.byType(LookPresetTile), findsWidgets);
    await tester.tap(find.bySemanticsLabel(l10n.editingCancel));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.editingDiscard);
    expect(find.byType(LookPresetTile), findsNothing);
    expect(
      (await detailOf(repository, id)).pages.first.look,
      PageLook.cleanColour,
    );
    expect(_undo(tester, id), isEmpty);
  });

  testWidgets('a double tap on a slider puts it back to unchanged', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    await _openEditor(tester, repository);
    final brightness = find.byType(Slider).first;
    await tester.drag(brightness, const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(_page(PageLook.cleanColour), findsNothing);
    final at = tester.getCenter(brightness);
    await tester.tapAt(at);
    await tester.pump(kDoubleTapMinTime);
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(_page(PageLook.cleanColour), findsOneWidget);
  });

  testWidgets('look thumbnails show skeletons until the engine answers', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final gate = Completer<void>();
    repository.beforePreview = (preview) async {
      if (preview.adjustment != null) await gate.future;
    };
    await _openEditor(tester, repository, settle: false);
    expect(find.byType(LookPresetTile), findsNWidgets(PageLook.values.length));
    expect(find.byType(BrickSkeleton), findsNWidgets(PageLook.values.length));
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(BrickSkeleton), findsNothing);
  });

  testWidgets('a page that cannot be previewed shows the reason in a banner '
      'with a way to try again', (tester) async {
    final repository = MemoryDocumentRepository()
      ..previewFailure = const DocumentImageUnreadable();
    await _openEditor(tester, repository);
    expect(
      find.widgetWithText(
        BrickStatusBanner,
        l10n.documentFailure(const DocumentImageUnreadable()),
      ),
      findsOneWidget,
    );
    repository.previewFailure = null;
    await tapText(tester, l10n.vaultRetry);
    expect(find.byType(LookPresetTile), findsNWidgets(PageLook.values.length));
  });

  testWidgets('a look that fails while editing is reported in a banner and '
      'the editor stays usable', (tester) async {
    final repository = MemoryDocumentRepository();
    await _openEditor(tester, repository);
    repository.previewFailure = const DocumentImageUnreadable();
    await tapText(tester, l10n.pageLook(PageLook.greyscale));
    expect(
      find.widgetWithText(
        BrickStatusBanner,
        l10n.documentFailure(const DocumentImageUnreadable()),
      ),
      findsOneWidget,
    );
    repository.previewFailure = null;
    await tapText(tester, l10n.pageLook(PageLook.original));
    expect(find.byType(BrickStatusBanner), findsNothing);
  });

  testWidgets('a PDF page opens to the reason it has no looks', (tester) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    repository.makePdfPage(id, 0);
    final page = (await detailOf(repository, id)).pages.first;
    await pumpEditing(tester, repository, AppRoutes.lookPath(id, page.id));
    expect(
      find.widgetWithText(
        BrickStatusBanner,
        l10n.documentFailure(const DocumentPdfPageFixed()),
      ),
      findsOneWidget,
    );
    expect(find.byType(LookPresetTile), findsNothing);
  });

  for (final size in const [Size(800, 600), Size(360, 640), Size(640, 360)]) {
    testWidgets('the look editor fits $size in dark, right-to-left, doubled '
        'text', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = MemoryDocumentRepository();
      await _openEditor(tester, repository, stressed: true);
      expect(find.text(l10n.editingDone), findsOneWidget);
      expect(
        find.byType(LookPresetTile),
        findsNWidgets(PageLook.values.length),
      );
      await tester.drag(find.byType(Slider).first, const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
