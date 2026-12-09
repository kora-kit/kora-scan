import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_card.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_screen.dart';
import 'package:brick_scan/features/documents/presentation/facing_split_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _back = CardBack(width: 300, height: 190, corners: null);

Future<(MemoryDocumentRepository, String)> _card({CardBack? back}) async {
  final repository = MemoryDocumentRepository();
  final created = await repository.createFromImages(
    folderId: null,
    title: 'Licence',
    imagePaths: const ['/tmp/front.jpg'],
  );
  final id = (created as Ok<ScanDocument, Object>).value.id;
  repository.makeCard(id, PageCard(paper: PageSize.a4, back: back));
  return (repository, id);
}

Future<void> _openActions(WidgetTester tester) async {
  await tester.tap(find.text(l10n.pageLabel(1)).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a card page offers each side and lists size and split with '
      'the reason they do not apply', (tester) async {
    final (repository, document) = await _card(back: _back);
    await pumpAt(tester, repository, AppRoutes.documentPath(document));
    await _openActions(tester);
    expect(find.text(l10n.pageAdjustFrontCorners), findsOneWidget);
    expect(find.text(l10n.pageAdjustBackCorners), findsOneWidget);
    expect(find.text(l10n.facingSplitAction), findsNothing);
    final split = find.text(l10n.editingNotForCard(l10n.facingSplitAction));
    await tester.ensureVisible(split);
    await tester.pumpAndSettle();
    await tester.tap(split);
    await tester.pumpAndSettle();
    expect(find.text(l10n.editingNotForCardReason), findsOneWidget);
    expect(find.byType(FacingSplitScreen), findsNothing);
  });

  testWidgets('a card without a back offers only the front', (tester) async {
    final (repository, document) = await _card();
    await pumpAt(tester, repository, AppRoutes.documentPath(document));
    await _openActions(tester);
    expect(find.text(l10n.pageAdjustFrontCorners), findsOneWidget);
    expect(find.text(l10n.pageAdjustBackCorners), findsNothing);
  });

  testWidgets('the back is adjusted within its own picture', (tester) async {
    final (repository, document) = await _card(back: _back);
    await pumpAt(tester, repository, AppRoutes.documentPath(document));
    await _openActions(tester);
    await tester.tap(find.text(l10n.pageAdjustBackCorners));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pageAdjustBackCorners), findsOneWidget);
    await tester.tap(find.text(l10n.cornerWholeImage));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cornerConfirm));
    await tester.pumpAndSettle();
    expect(find.byType(CornerEditorScreen), findsNothing);
    final detail = (await repository.getDocument(
      document,
    ) as Ok<DocumentDetail, Object>).value;
    final page = detail.pages.single;
    expect(page.card?.back?.corners, PageCorners.wholeImage(300, 190));
    expect(page.corners, isNot(PageCorners.wholeImage(300, 190)));
  });
}
