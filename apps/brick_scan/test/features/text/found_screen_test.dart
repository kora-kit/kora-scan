import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/presentation/found_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'text_harness.dart';

FoundLine _line(String pageId, String text, double y) =>
    (pageId: pageId, text: text, x: 0.1, y: y, width: 0.5, height: 0.05);

Future<void> _open(
  WidgetTester tester,
  List<FoundLine> Function(List<String> pageIds) found, {
  bool stressed = false,
}) async {
  final documents = MemoryDocumentRepository();
  final created = await documents.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: ['/tmp/0.jpg', '/tmp/1.jpg', '/tmp/2.jpg'],
  );
  final id = (created as Ok<ScanDocument, DocumentFailure>).value.id;
  final detail = await documents.getDocument(id);
  final pages = [
    for (final page
        in (detail as Ok<DocumentDetail, DocumentFailure>).value.pages)
      page.id,
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentRepositoryProvider.overrideWithValue(documents),
        textRepositoryProvider.overrideWithValue(
          MemoryTextRepository(found: found(pages)),
        ),
      ],
      child: MaterialApp(
        theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
        builder: stressed
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              )
            : null,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FoundScreen(documentId: id, query: 'rent'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('matches are stepped through in page order across pages', (
    tester,
  ) async {
    await _open(
      tester,
      (pages) => [
        _line(pages[0], 'Rent due', 0.1),
        _line(pages[0], 'Rent paid', 0.4),
        _line(pages[2], 'Rent review', 0.2),
      ],
    );
    expect(find.text(textL10n.foundPosition(1, 3, 1)), findsOneWidget);
    expect(
      find.bySemanticsLabel(textL10n.foundOnPage(2, 1, 'Rent due')),
      findsOneWidget,
    );
    await tester.tap(find.text(textL10n.foundNext));
    await tester.pumpAndSettle();
    await tester.tap(find.text(textL10n.foundNext));
    await tester.pumpAndSettle();
    expect(find.text(textL10n.foundPosition(3, 3, 3)), findsOneWidget);
    expect(
      find.bySemanticsLabel(textL10n.foundOnPage(1, 1, 'Rent review')),
      findsOneWidget,
    );
    await tester.tap(find.text(textL10n.foundNext));
    await tester.pumpAndSettle();
    expect(find.text(textL10n.foundPosition(3, 3, 3)), findsOneWidget);
    await tester.tap(find.text(textL10n.foundPrevious));
    await tester.pumpAndSettle();
    expect(find.text(textL10n.foundPosition(2, 3, 1)), findsOneWidget);
  });

  testWidgets('words that are on no page say so, without step buttons', (
    tester,
  ) async {
    await _open(tester, (_) => const []);
    expect(find.text(textL10n.foundNothingTitle), findsOneWidget);
    expect(find.text(textL10n.foundNext), findsNothing);
  });

  testWidgets('fits dark, right-to-left and double-size text', (tester) async {
    await _open(
      tester,
      (pages) => [_line(pages[1], 'Rent due', 0.1)],
      stressed: true,
    );
    expect(find.text(textL10n.foundPosition(1, 1, 2)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
