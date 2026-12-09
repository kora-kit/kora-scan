import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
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
    await tapText(tester, exportL10n.exportKindText);
    expect(find.text(exportL10n.exportTextWithImages), findsNothing);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.textExports.single, (
      kind: TextFileKind.plain,
      destination: '/private/Lease 2026.txt',
      marker: 'Page {page}',
      withImages: false,
    ));
    expect(target.shared.single.$2, TextFileKind.plain.mimeType);
    expect(target.released, ['/private']);
  });

  testWidgets('a Word file can carry the page images', (tester) async {
    final repository = MemoryExportRepository();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tapText(tester, exportL10n.exportFormatWord);
    await tapText(tester, exportL10n.exportTextWithImages);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.textExports.single.withImages, isTrue);
    expect(target.shared.single.$1, ['/private/Lease 2026.docx']);
  });

  testWidgets('unread pages offer to finish reading or export what is ready', (
    tester,
  ) async {
    await openExportSheet(
      tester,
      MemoryExportRepository(),
      ExportTargetSpy(),
      textStates: [
        PageTextState.done,
        PageTextState.stopped,
        PageTextState.none,
      ],
      stressed: true,
    );
    expect(find.text(exportL10n.exportTextUnread(2)), findsNothing);
    await tapText(tester, exportL10n.exportKindText);
    expect(find.text(exportL10n.exportTextUnread(2)), findsOneWidget);
    expect(find.text(exportL10n.exportFinishReading), findsOneWidget);
    expect(find.text(exportL10n.exportWhatIsReady), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a document with no read text cannot be shared as text', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    await openExportSheet(
      tester,
      repository,
      ExportTargetSpy(),
      textStates: List.filled(3, PageTextState.none),
    );
    await tapText(tester, exportL10n.exportFormatWord);
    expect(find.text(exportL10n.exportNoText), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.textExports, isEmpty);
  });
}
