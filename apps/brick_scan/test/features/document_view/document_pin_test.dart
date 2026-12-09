import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';

Future<ScanDocument> _scan(MemoryDocumentRepository repository) async {
  final created = await repository.createFromImages(
    folderId: null,
    title: 'Scan 9 Dec 2026, 1 page',
    imagePaths: ['/tmp/0.jpg'],
  );
  return (created as Ok<ScanDocument, Object>).value;
}

MemoryTextRepository _ideas() => MemoryTextRepository(
  ideas: (headings: ['Electricity statement'], date: null),
);

void main() {
  testWidgets('pinning from the more menu offers undo and then unpin', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository);
    await pumpAt(tester, repository, AppRoutes.documentPath(scan.id));
    await openMore(tester);
    await chooseInMenu(tester, l10n.documentToolPin);
    expect(repository.documentById(scan.id)?.pinnedAt, isNotNull);
    expect(find.text(l10n.libraryPinnedNotice(1)), findsOneWidget);
    await openMore(tester);
    expect(find.text(l10n.documentToolUnpin), findsOneWidget);
    expect(find.text(l10n.documentToolPin), findsNothing);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.documentUndo));
    await tester.pumpAndSettle();
    expect(repository.documentById(scan.id)?.pinnedAt, isNull);
  });

  testWidgets('title ideas appear while the title is the default', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository);
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(scan.id),
      texts: _ideas(),
    );
    expect(find.text(l10n.documentSuggestionsTitle), findsOneWidget);
  });

  testWidgets('a renamed document shows no title ideas', (tester) async {
    final repository = MemoryDocumentRepository();
    final scan = await _scan(repository);
    await repository.renameDocument(scan.id, 'Electricity');
    await pumpAt(
      tester,
      repository,
      AppRoutes.documentPath(scan.id),
      texts: _ideas(),
    );
    expect(find.text(l10n.documentSuggestionsTitle), findsNothing);
  });
}
