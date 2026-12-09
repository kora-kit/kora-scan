import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/document_screen.dart';
import 'package:brick_scan/features/pdf_import/data/memory_pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

final String _taxes = AppRoutes.folderLocation(id: 'folder-1', name: 'Taxes');

Future<List<ScanDocument>> _listed(
  MemoryDocumentRepository repository,
  String? folderId,
) async => switch (await repository.listDocuments(folderId)) {
  Ok(:final value) => value,
  Err() => const [],
};

Future<void> _chooseImport(WidgetTester tester, String choice) async {
  await tester.tap(find.text(l10n.documentsImport));
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a folder without scans shows the empty state', (tester) async {
    await pumpAt(tester, MemoryDocumentRepository(), _taxes);
    expect(find.text(l10n.documentsEmptyTitle), findsOneWidget);
  });

  testWidgets(
    'imported images become one scan here and the picks are discarded',
    (tester) async {
      final repository = MemoryDocumentRepository();
      final source = FakeImageSource()
        ..picks.add(const ImagesChosen(['/tmp/a.jpg', '/tmp/b.jpg']));
      await pumpAt(tester, repository, _taxes, source: source);
      await _chooseImport(tester, l10n.documentsImportImages);
      expect(find.text(l10n.defaultTitle(importedAt, 2)), findsOneWidget);
      expect(find.text(l10n.documentsPageCount(2)), findsOneWidget);
      expect((await _listed(repository, 'folder-1')).single.pageCount, 2);
      expect(await _listed(repository, null), isEmpty);
      expect(source.discarded, 1);
    },
  );

  testWidgets('a cancelled pick changes nothing', (tester) async {
    final repository = MemoryDocumentRepository();
    await pumpAt(tester, repository, _taxes);
    await _chooseImport(tester, l10n.documentsImportImages);
    expect(find.text(l10n.documentsEmptyTitle), findsOneWidget);
    expect(await _listed(repository, 'folder-1'), isEmpty);
  });

  testWidgets('an unreadable image is explained and nothing is stored', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository(
      unreadablePaths: {'/tmp/notes.heic'},
    );
    final source = FakeImageSource()
      ..picks.add(const ImagesChosen(['/tmp/a.jpg', '/tmp/notes.heic']));
    await pumpAt(tester, repository, _taxes, source: source);
    await _chooseImport(tester, l10n.documentsImportImages);
    expect(find.text(l10n.documentFailureImageUnreadable), findsOneWidget);
    expect(find.text(l10n.documentsEmptyTitle), findsOneWidget);
    expect(source.discarded, 1);
  });

  testWidgets('a load failure is explained and retry recovers', (tester) async {
    final repository = MemoryDocumentRepository(
      loadFailure: const DocumentUnexpected('storage.io'),
    );
    await pumpAt(tester, repository, _taxes);
    expect(find.text(l10n.documentFailureUnexpected('storage.io')), findsOne);
    repository.loadFailure = null;
    await tester.tap(find.text(l10n.vaultRetry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.documentsEmptyTitle), findsOneWidget);
  });

  testWidgets('a listed scan fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    final repository = MemoryDocumentRepository();
    await repository.createFromImages(
      folderId: 'folder-1',
      title: 'A rather long title for a scanned lease agreement',
      imagePaths: const ['/tmp/a.jpg'],
    );
    await pumpAt(tester, repository, _taxes, stressed: true);
    expect(find.text(l10n.documentsPageCount(1)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each picked PDF is imported here and refusals are listed', (
    tester,
  ) async {
    final pdfs = MemoryPdfImportRepository(
      refusals: {'/tmp/locked.pdf': const PdfProtected()},
    );
    final source = MemoryPdfFileSource(const [
      (path: '/tmp/lease.pdf', name: 'Lease 2026.pdf'),
      (path: '/tmp/locked.pdf', name: 'locked.pdf'),
    ]);
    await pumpAt(
      tester,
      MemoryDocumentRepository(),
      _taxes,
      pdfs: pdfs,
      pdfSource: source,
    );
    await _chooseImport(tester, l10n.documentsImportPdfs);
    expect(pdfs.imported.single.title, 'Lease 2026');
    expect(pdfs.imported.single.folderId, 'folder-1');
    expect(find.text(l10n.pdfImportSummary(1, 1)), findsOneWidget);
    expect(find.text('locked.pdf'), findsOneWidget);
    expect(find.text(l10n.pdfImportProtected), findsOneWidget);
    expect(find.text(l10n.exportImportAdviceProtected), findsNothing);
    await tester.tap(find.text('locked.pdf'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.exportImportAdviceProtected), findsOneWidget);
    expect(source.discarded, 1);
    await tester.tap(find.text('Lease 2026'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pdfImportSummaryTitle), findsNothing);
    expect(find.byType(DocumentScreen), findsOneWidget);
  });

  testWidgets('picked text and Markdown files are imported here by name and '
      'a refused one says why', (tester) async {
    final pdfs = MemoryPdfImportRepository(
      refusals: {'/tmp/party.txt': const TextFileCharacters()},
    );
    final source = MemoryPdfFileSource(const [
      (path: '/tmp/notes.md', name: 'Meeting notes.md'),
      (path: '/tmp/list.txt', name: 'Shopping.TXT'),
      (path: '/tmp/party.txt', name: 'party.txt'),
    ]);
    await pumpAt(
      tester,
      MemoryDocumentRepository(),
      _taxes,
      pdfs: pdfs,
      textSource: source,
    );
    await _chooseImport(tester, l10n.documentsImportTextFiles);
    expect(pdfs.imported.map((file) => file.title), [
      'Meeting notes',
      'Shopping',
    ]);
    expect(pdfs.imported.map((file) => file.path), [
      '/tmp/notes.md',
      '/tmp/list.txt',
    ]);
    expect(pdfs.imported.first.folderId, 'folder-1');
    expect(find.text(l10n.pdfImportSummary(2, 1)), findsOneWidget);
    expect(find.text(l10n.textImportCharacters), findsOneWidget);
    await tester.tap(find.text('party.txt'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.textImportAdviceCharacters), findsOneWidget);
    expect(source.discarded, 1);
  });

  testWidgets('each scan says how far its text has been read', (tester) async {
    final repository = MemoryDocumentRepository();
    final ids = <String>[];
    for (final title in ['Read', 'Paused', 'Untouched']) {
      final made = await repository.createFromImages(
        folderId: 'folder-1',
        title: title,
        imagePaths: ['/tmp/$title.jpg'],
      );
      ids.add((made as Ok<ScanDocument, DocumentFailure>).value.id);
    }
    final texts = MemoryTextRepository(
      documents: {
        ids[0]: [PageTextState.done],
        ids[1]: [PageTextState.stopped],
        ids[2]: [PageTextState.none],
      },
    );
    await pumpAt(tester, repository, _taxes, texts: texts, stressed: true);
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.textChipDone.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.textChipStopped.toUpperCase()), findsOneWidget);
    expect(find.byType(BrickStatusChip), findsNWidgets(2));
  });
}
