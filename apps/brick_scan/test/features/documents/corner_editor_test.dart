import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_screen.dart';
import 'package:brick_scan/features/documents/presentation/corner_handle.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const _detected = PageCorners(
  topLeft: Offset(20, 20),
  topRight: Offset(100, 20),
  bottomRight: Offset(100, 140),
  bottomLeft: Offset(20, 140),
);

typedef _Opened = ({
  MemoryDocumentRepository repository,
  String doc,
  String page,
});

Future<_Opened> _open(
  WidgetTester tester, {
  PageCorners? detected = _detected,
  bool stressed = false,
}) async {
  final repository = MemoryDocumentRepository(detected: detected);
  final created = await repository.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: const ['/tmp/a.jpg'],
  );
  final doc = (created as Ok<ScanDocument, Object>).value.id;
  final page = (await _detail(repository, doc)).pages.single.id;
  await pumpAt(tester, repository, AppRoutes.vault, stressed: stressed);
  final context = tester.element(find.byType(BrickScaffold));
  unawaited(GoRouterHelper(context).push(AppRoutes.cornersPath(doc, page)));
  await tester.pumpAndSettle();
  return (repository: repository, doc: doc, page: page);
}

Future<DocumentDetail> _detail(MemoryDocumentRepository r, String id) async =>
    (await r.getDocument(id) as Ok<DocumentDetail, Object>).value;

PageCorners _corners(WidgetTester tester, _Opened opened) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(CornerEditorScreen)),
  );
  final state = container.read(
    cornerEditorControllerProvider(opened.doc, opened.page, false),
  );
  return (state.value! as Ok<CornerEditorState, Object>).value.corners;
}

Finder _handle(String label) => find.bySemanticsLabel(label);

Corner? _focusedCorner() => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<CornerHandle>()
    ?.corner;

Future<List<Corner>> _tabThroughCorners(WidgetTester tester) async {
  final visited = <Corner>[];
  for (var i = 0; i < 12 && visited.length < 4; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final corner = _focusedCorner();
    if (corner != null && !visited.contains(corner)) visited.add(corner);
  }
  return visited;
}

Future<void> _focus(WidgetTester tester, Corner corner) async {
  for (var i = 0; i < 12 && _focusedCorner() != corner; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  expect(_focusedCorner(), corner);
}

BrickButton _confirm(WidgetTester tester) => tester.widget<BrickButton>(
  find.widgetWithText(BrickButton, l10n.cornerConfirm),
);

void main() {
  testWidgets('tab visits the corners clockwise from top left', (tester) async {
    await _open(tester);
    expect(await _tabThroughCorners(tester), Corner.values);
  });

  testWidgets('n small nudges one way and n back return the corner', (
    tester,
  ) async {
    final opened = await _open(tester);
    final start = _corners(tester, opened);
    await _focus(tester, Corner.topLeft);
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }
    await tester.pump();
    expect(_corners(tester, opened), isNot(start));
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    }
    await tester.pump();
    expect(_corners(tester, opened), start);
  });

  testWidgets('a corner dragged past the picture stops on its edge', (
    tester,
  ) async {
    final opened = await _open(tester);
    await tester.drag(_handle(l10n.cornerTopLeft), const Offset(-900, -900));
    await tester.pumpAndSettle();
    expect(_corners(tester, opened).topLeft, Offset.zero);
  });

  testWidgets('crossed corners disable confirm, say why, and store nothing', (
    tester,
  ) async {
    final opened = await _open(tester);
    await tester.drag(_handle(l10n.cornerTopLeft), const Offset(900, 0));
    await tester.pumpAndSettle();
    expect(find.text(l10n.cornerProblemNotConvex), findsOneWidget);
    expect(_confirm(tester).onPressed, isNull);
    final stored = (await _detail(opened.repository, opened.doc)).pages;
    expect(stored.single.corners, _detected);
  });

  testWidgets('confirmed corners are stored and the editor closes', (
    tester,
  ) async {
    final opened = await _open(tester);
    await tester.tap(find.text(l10n.cornerWholeImage));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cornerConfirm));
    await tester.pumpAndSettle();
    expect(find.byType(CornerEditorScreen), findsNothing);
    final stored = (await _detail(opened.repository, opened.doc)).pages;
    expect(
      stored.single.corners,
      PageCorners.wholeImage(
        MemoryDocumentRepository.pageWidth,
        MemoryDocumentRepository.pageHeight,
      ),
    );
  });

  testWidgets('reset brings back the detected edges', (tester) async {
    final opened = await _open(tester);
    await tester.tap(find.text(l10n.cornerWholeImage));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cornerResetDetected));
    await tester.pumpAndSettle();
    expect(_corners(tester, opened), _detected);
  });

  testWidgets('with nothing detected, reset is unavailable and says why', (
    tester,
  ) async {
    await _open(tester, detected: null);
    final reset = tester.widget<BrickRoundButton>(
      find.widgetWithText(BrickRoundButton, l10n.cornerResetDetected),
    );
    expect(reset.onPressed, isNull);
    expect(find.text(l10n.editingNoEdges), findsOneWidget);
    expect(find.text(l10n.cornerWholeImage), findsOneWidget);
  });

  testWidgets('a screen reader can nudge a corner and hear where it is', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final opened = await _open(tester);
    final node = tester.getSemantics(_handle(l10n.cornerTopLeft));
    expect(node.value, l10n.cornerPosition(17, 13));
    final action = CustomSemanticsAction.getIdentifier(
      CustomSemanticsAction(label: l10n.cornerMoveFarRight),
    );
    node.owner!.performAction(node.id, SemanticsAction.customAction, action);
    await tester.pump();
    expect(_corners(tester, opened).topLeft.dx, greaterThan(20));
    handle.dispose();
  });

  testWidgets('the editor fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    await _open(tester, stressed: true);
    expect(find.text(l10n.cornerConfirm), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
