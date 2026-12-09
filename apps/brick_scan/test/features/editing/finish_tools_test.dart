import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/page_tool.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

void main() {
  testWidgets('brightness set on one page can be spread to every page, '
      'and undo puts the other page back', (tester) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 2);
    await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
    await tapText(tester, l10n.editingMore);
    await tapText(tester, l10n.editingBrightness);
    await tester.drag(find.byType(Slider).first, const Offset(80, 0));
    await tester.pumpAndSettle();
    final first = (await detailOf(repository, id)).pages;
    expect(first[1].brightness, greaterThan(0));
    expect(first[0].brightness, 0);
    await tapText(tester, l10n.adjustEveryPage);
    final spread = (await detailOf(repository, id)).pages;
    expect(spread[0].brightness, spread[1].brightness);
    await tester.tap(find.bySemanticsLabel(l10n.editingClose).last);
    await tester.pumpAndSettle();
    await tapText(tester, l10n.editingUndo);
    final undone = (await detailOf(repository, id)).pages;
    expect(undone[0].brightness, 0);
    expect(undone[1].brightness, first[1].brightness);
  });

  testWidgets('a trimmed frame is applied, a frame too small to read is '
      'refused with a reason, and undo restores the whole page', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    final page = (await detailOf(repository, id)).pages.single;
    await pumpEditing(tester, repository, AppRoutes.trimPath(id, page.id));
    final corner = find.bySemanticsLabel(l10n.cornerBottomRight);
    await tester.drag(corner, const Offset(-400, -400));
    await tester.pumpAndSettle();
    expect(find.text(l10n.trimTooSmall), findsOneWidget);
    expect(
      tester
          .widget<BrickButton>(find.widgetWithText(BrickButton, l10n.trimApply))
          .onPressed,
      isNull,
    );
    await tapText(tester, l10n.trimWholePage);
    await tester.drag(corner, const Offset(-30, -30));
    await tester.pumpAndSettle();
    expect(find.text(l10n.trimTooSmall), findsNothing);
    await tester.tap(find.text(l10n.trimApply));
    await tester.pumpAndSettle();
    final trim = (await detailOf(repository, id)).pages.single.trim;
    expect(trim, isNotNull);
    expect(trim!.width, lessThan(1));
    expect(trim.x, 0);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BrickScaffold).first),
    );
    await container.read(editHistoryProvider(id).notifier).undo();
    expect((await detailOf(repository, id)).pages.single.trim, isNull);
  });

  testWidgets('trim and brightness are offered on scanned pages and '
      'refused with a reason on PDF pages', (tester) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 2);
    repository.makePdfPage(id, 1);
    await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
    await tapText(tester, l10n.editingMore);
    expect(find.text(l10n.editingNotForPdf(l10n.editingTrim)), findsOneWidget);
    expect(
      find.text(l10n.editingNotForPdf(l10n.editingBrightness)),
      findsOneWidget,
    );
    final scanned = (await detailOf(repository, id)).pages.first;
    expect(l10n.toolLabel(PageTool.trim, scanned), l10n.editingTrim);
    expect(
      l10n.toolLabel(PageTool.brightness, scanned),
      l10n.editingBrightness,
    );
  });

  test('corners that leave a trim too small drop it, '
      'and undo brings back both trim and corners', () async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    final page = (await detailOf(repository, id)).pages.single;
    const trim = PageTrim(x: 0.1, y: 0.1, width: 0.3, height: 0.5);
    await repository.setTrim(page.id, trim);
    final container = ProviderContainer(
      overrides: [documentRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final provider = cornerEditorControllerProvider(id, page.id, false);
    container
      ..listen(provider, (_, _) {})
      ..listen(editHistoryProvider(id), (_, _) {});
    await container.read(provider.future);
    final editor = container.read(provider.notifier);
    const narrow = PageCorners(
      topLeft: Offset.zero,
      topRight: Offset(70, 0),
      bottomRight: Offset(70, 159),
      bottomLeft: Offset(0, 159),
    );
    for (final corner in Corner.values) {
      editor.moveCorner(corner, narrow[corner]);
    }
    expect(editor.dropsTrim(), isTrue);
    expect(await editor.confirm(), isNull);
    final changed = (await detailOf(repository, id)).pages.single;
    expect(changed.trim, isNull);
    expect(changed.corners, narrow);
    await container.read(editHistoryProvider(id).notifier).undo();
    final restored = (await detailOf(repository, id)).pages.single;
    expect(restored.trim, trim);
    expect(restored.corners, page.corners);
  });

  testWidgets('the crop choice lists the crop tool used last first', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    await pumpEditing(tester, repository, AppRoutes.reviewLocation(id));
    double top(String label) => tester.getTopLeft(find.text(label).last).dy;
    await tapText(tester, l10n.editingCrop);
    expect(top(l10n.pageAdjustCorners), lessThan(top(l10n.editingTrim)));
    await tapText(tester, l10n.editingTrim);
    expect(find.text(l10n.trimApply), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, l10n.editingCrop);
    expect(top(l10n.editingTrim), lessThan(top(l10n.pageAdjustCorners)));
  });

  testWidgets('the trim screen fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    final page = (await detailOf(repository, id)).pages.single;
    await pumpEditing(
      tester,
      repository,
      AppRoutes.trimPath(id, page.id),
      stressed: true,
    );
    expect(find.text(l10n.trimApply), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the brightness sheet fits in dark, right-to-left, doubled '
      'text', (tester) async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 2);
    await pumpEditing(
      tester,
      repository,
      AppRoutes.reviewLocation(id),
      stressed: true,
    );
    await tapText(tester, l10n.editingMore);
    await tapText(tester, l10n.editingBrightness);
    expect(find.text(l10n.adjustEveryPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
