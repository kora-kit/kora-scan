import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_screen.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'editing_harness.dart';

const _detected = PageCorners(
  topLeft: Offset(20, 20),
  topRight: Offset(100, 20),
  bottomRight: Offset(100, 140),
  bottomLeft: Offset(20, 140),
);

Future<(MemoryDocumentRepository, String, String)> _open(
  WidgetTester tester,
) async {
  final repository = MemoryDocumentRepository(detected: _detected);
  final id = await scanOf(repository, 2);
  final page = (await detailOf(repository, id)).pages.first.id;
  await pumpEditing(tester, repository, AppRoutes.cornersPath(id, page));
  return (repository, id, page);
}

Future<void> _back(WidgetTester tester) async {
  final state = tester.state<NavigatorState>(find.byType(Navigator).first);
  await state.maybePop();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('leaving with changed corners asks, and discarding keeps the '
      'stored corners', (tester) async {
    final (repository, id, page) = await _open(tester);
    final before = (await detailOf(repository, id)).pages.first.corners;
    await tapText(tester, l10n.cornerWholeImage);
    await _back(tester);
    expect(find.text(l10n.editingDiscardTitle), findsOneWidget);
    await tapText(tester, l10n.editingKeepEditing);
    expect(find.byType(CornerEditorScreen), findsOneWidget);
    await _back(tester);
    await tapText(tester, l10n.editingDiscard);
    expect(find.byType(CornerEditorScreen), findsNothing);
    expect((await detailOf(repository, id)).pages.first.corners, before);
  });

  testWidgets('leaving without a change does not ask', (tester) async {
    await _open(tester);
    await _back(tester);
    expect(find.text(l10n.editingDiscardTitle), findsNothing);
    expect(find.byType(CornerEditorScreen), findsNothing);
  });

  testWidgets('corners and a turn confirmed together are undone in one step', (
    tester,
  ) async {
    final (repository, id, page) = await _open(tester);
    await tapText(tester, l10n.cornerWholeImage);
    await tapText(tester, l10n.editingTurnRight);
    await tapText(tester, l10n.cornerConfirm);
    final done = (await detailOf(repository, id)).pages.first;
    expect(done.corners, PageCorners.wholeImage(done.width, done.height));
    expect(done.quarterTurns, 1);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    );
    await container.read(editHistoryProvider(id).notifier).undo();
    final undone = (await detailOf(repository, id)).pages.first;
    expect(undone.quarterTurns, 0);
    expect(undone.corners, isNot(done.corners));
  });

  testWidgets('a chosen corner moves with the arrow buttons and the editor '
      'undo takes it back', (tester) async {
    await _open(tester);
    await tester.tap(find.bySemanticsLabel(l10n.cornerTopLeft));
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.editingCornerChosen(l10n.cornerTopLeft)),
      findsOneWidget,
    );
    final before = tester.getSemantics(
      find.bySemanticsLabel(l10n.cornerTopLeft),
    );
    final start = before.value;
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pumpAndSettle();
    final moved = tester
        .getSemantics(find.bySemanticsLabel(l10n.cornerTopLeft))
        .value;
    expect(moved, isNot(start));
    await tester.tap(find.byIcon(Icons.undo_rounded));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel(l10n.cornerTopLeft)).value,
      start,
    );
  });
}
