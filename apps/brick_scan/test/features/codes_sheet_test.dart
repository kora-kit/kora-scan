import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/codes/data/memory_code_actions.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:flutter_test/flutter_test.dart';

import 'documents/harness.dart';

Future<(MemoryDocumentRepository, String)> _flyer(List<PageCode> codes) async {
  final repository = MemoryDocumentRepository()..codes = codes;
  final created = await repository.createFromImages(
    folderId: null,
    title: 'Flyer',
    imagePaths: ['/tmp/flyer.jpg'],
  );
  return (repository, (created as Ok<ScanDocument, Object>).value.id);
}

Future<void> _openCodes(WidgetTester tester) async {
  await tester.tap(find.text(l10n.pageLabel(1)).first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(l10n.codesAction));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.codesAction));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a web address is shown in full and opened only on request', (
    tester,
  ) async {
    const address = 'https://example.org/menu?table=4';
    final actions = MemoryCodeActions();
    final (repository, document) = await _flyer(const [
      ReadableCode(text: address, webAddress: true),
      UnreadableCode(),
    ]);
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(document),
      codeActions: actions,
    );
    await _openCodes(tester);
    expect(find.text(address), findsOneWidget);
    expect(find.text(l10n.codesUnreadable), findsOneWidget);
    expect(actions.opened, isEmpty);
    await tester.tap(find.text(address));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.codesOpen));
    await tester.pumpAndSettle();
    expect(actions.opened, [address]);
  });

  testWidgets('plain text can be copied but never opened', (tester) async {
    final actions = MemoryCodeActions();
    final (repository, document) = await _flyer(const [
      ReadableCode(text: 'tel:+15550100', webAddress: false),
    ]);
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(document),
      codeActions: actions,
    );
    await _openCodes(tester);
    await tester.tap(find.text('tel:+15550100'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.codesOpen), findsNothing);
    await tester.tap(find.text(l10n.codesCopy));
    await tester.pumpAndSettle();
    expect(actions.copied, ['tel:+15550100']);
  });

  testWidgets('a page without codes says so', (tester) async {
    final (repository, document) = await _flyer(const []);
    await pumpAt(tester, repository, AppRoutes.documentPath(document));
    await _openCodes(tester);
    expect(find.text(l10n.codesNone), findsOneWidget);
  });
}
