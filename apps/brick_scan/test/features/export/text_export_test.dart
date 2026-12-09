import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

void main() {
  testWidgets('plain text is shared as a text file with worded page marks', (
    tester,
  ) async {
    final repository = MemoryExportRepository(pageCount: 3);
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportKindText));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportTextWithImages), findsNothing);
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.textExports.single, (
      kind: TextFileKind.plain,
      destination: '/private/Lease 2026.txt',
      marker: 'Page {page}',
      withImages: false,
    ));
    expect(target.shared.single.$1, ['/private/Lease 2026.txt']);
    expect(target.shared.single.$2, 'text/plain');
    expect(target.released, ['/private']);
  });

  testWidgets('a Word file can carry the page images', (tester) async {
    final repository = MemoryExportRepository();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportKindText));
    await tester.pumpAndSettle();
    await tester.tap(find.text(exportL10n.exportTextWord));
    await tester.pumpAndSettle();
    await tester.tap(find.text(exportL10n.exportTextWithImages));
    await tester.pumpAndSettle();
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.textExports.single.kind, TextFileKind.word);
    expect(repository.textExports.single.withImages, isTrue);
    expect(target.shared.single.$1, ['/private/Lease 2026.docx']);
  });

  testWidgets('pages not read yet are announced before a text export', (
    tester,
  ) async {
    final texts = MemoryTextRepository(
      documents: {
        exportedDocument.id: [
          PageTextState.done,
          PageTextState.stopped,
          PageTextState.none,
        ],
      },
    );
    await openExportSheet(
      tester,
      MemoryExportRepository(),
      ExportTargetSpy(),
      texts: texts,
      stressed: true,
    );
    expect(find.text(exportL10n.exportTextUnread(2)), findsNothing);
    await tester.tap(find.text(exportL10n.exportKindText));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportTextUnread(2)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
