import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/presentation/search_controller.dart';
import 'package:brick_scan/features/text/presentation/search_screen.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'text_harness.dart';

Future<void> _type(WidgetTester tester, String words) async {
  await tester.enterText(find.byType(EditableText), words);
  await tester.pump(searchPause);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('typed words are searched after a pause and shown marked', (
    tester,
  ) async {
    final repository = MemoryTextRepository(
      hits: [
        hit('d1', 'Lease', excerpt: 'the invoice for March'),
        hit('d2', 'Invoice 12'),
      ],
    );
    await pumpText(tester, repository, const SearchScreen(folderId: null));
    expect(find.text(textL10n.searchStartTitle), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'inv');
    await tester.pump(searchPause ~/ 2);
    expect(repository.searches, isEmpty);
    await tester.enterText(find.byType(EditableText), 'invoice');
    await tester.pump(searchPause);
    await tester.pumpAndSettle();

    expect(repository.searches, [(query: 'invoice', folderId: null)]);
    expect(find.text('Lease'), findsOneWidget);
    expect(find.text(textL10n.searchTitleMatch), findsOneWidget);
    final excerpt = tester.widget<RichText>(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText() == 'the invoice for March',
      ),
    );
    final styles = <String, TextDecoration?>{};
    excerpt.text.visitChildren((span) {
      if (span is TextSpan && span.text != null) {
        styles[span.text!] = span.style?.decoration;
      }
      return true;
    });
    expect(styles['invoice'], TextDecoration.underline);
    expect(styles['the '], isNot(TextDecoration.underline));
  });

  testWidgets('a folder search can be widened to every folder', (tester) async {
    final repository = MemoryTextRepository(
      hits: [
        hit('d1', 'Inside', folderId: 'f1'),
        hit('d2', 'Outside'),
      ],
    );
    await pumpText(tester, repository, const SearchScreen(folderId: 'f1'));
    await _type(tester, 'side');
    expect(find.text('Inside'), findsOneWidget);
    expect(find.text('Outside'), findsNothing);

    await tester.tap(find.text(textL10n.searchEverywhere));
    await tester.pump(searchPause);
    await tester.pumpAndSettle();
    expect(repository.searches.last, (query: 'side', folderId: null));
    expect(find.text('Outside'), findsOneWidget);
  });

  testWidgets('no match and a failure are both said plainly', (tester) async {
    final repository = MemoryTextRepository();
    await pumpText(tester, repository, const SearchScreen(folderId: null));
    await _type(tester, 'zebra');
    expect(find.text(textL10n.searchNothingTitle), findsOneWidget);

    repository.failure = const TextUnexpected('storage.failed');
    await _type(tester, 'zebras');
    expect(
      find.text(textL10n.textFailureUnexpected('storage.failed')),
      findsOneWidget,
    );
  });

  testWidgets('fits dark, right-to-left and double-size text', (tester) async {
    final repository = MemoryTextRepository(
      hits: [hit('d1', 'Lease', folderId: 'f1', excerpt: 'the invoice for')],
    );
    await pumpText(
      tester,
      repository,
      const SearchScreen(folderId: 'f1'),
      stressed: true,
    );
    await _type(tester, 'invoice');
    expect(find.byType(BrickListItem), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
