import 'package:brick_scan/features/markup/data/markup_providers.dart';
import 'package:brick_scan/features/markup/data/memory_markup_repository.dart';
import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/markup/presentation/markup_canvas.dart';
import 'package:brick_scan/features/markup/presentation/markup_screen.dart';
import 'package:brick_scan/features/markup/presentation/markup_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();
const _page = 'page-1';

const _highlight = Marking(
  id: 'h1',
  kind: MarkingKind.highlight,
  colour: 'yellow',
  width: 0.03,
  points: [(x: 0.2, y: 0.3), (x: 0.7, y: 0.3)],
);

const _note = Marking(
  id: 'n1',
  kind: MarkingKind.note,
  colour: 'ink',
  at: (x: 0.5, y: 0.8),
  note: 'Ask about the deposit before signing anything at all',
);

Future<void> _open(
  WidgetTester tester,
  MemoryMarkupRepository repository, {
  bool stressed = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [markupRepositoryProvider.overrideWithValue(repository)],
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
        home: const MarkupScreen(pageId: _page),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Offset _spot(WidgetTester tester, double x, double y) {
  final box = tester.getRect(find.bySemanticsLabel(_l10n.markupPageLabel));
  return Offset(box.left + box.width * x, box.top + box.height * y);
}

Future<void> _choose(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).first);
  await tester.tap(find.text(label).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a drag with the highlighter leaves one highlight stroke', (
    tester,
  ) async {
    final repository = MemoryMarkupRepository();
    await _open(tester, repository);
    await tester.dragFrom(_spot(tester, 0.2, 0.5), const Offset(60, 0));
    await tester.pumpAndSettle();
    final made = repository.of(_page).single;
    expect(made.kind, MarkingKind.highlight);
    expect(made.colour, 'yellow');
    expect(made.width, highlightWidths[1]);
    expect(made.points.length, greaterThan(1));
    expect(made.points.last.x, greaterThan(made.points.first.x));
  });

  testWidgets('the chosen pen colour and width are used for the stroke', (
    tester,
  ) async {
    final repository = MemoryMarkupRepository();
    await _open(tester, repository);
    await _choose(tester, _l10n.markupPen);
    await _choose(tester, _l10n.markupColourRed);
    await _choose(tester, _l10n.markupWidthThick);
    await tester.dragFrom(_spot(tester, 0.3, 0.3), const Offset(0, 40));
    await tester.pumpAndSettle();
    final made = repository.of(_page).single;
    expect(
      (made.kind, made.colour, made.width),
      (MarkingKind.pen, 'red', penWidths[2]),
    );
  });

  testWidgets('a note is typed where the page was tapped and can be edited', (
    tester,
  ) async {
    final repository = MemoryMarkupRepository();
    await _open(tester, repository);
    await _choose(tester, _l10n.markupNote);
    await tester.tapAt(_spot(tester, 0.25, 0.75));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.markupNoteSave));
    await tester.pumpAndSettle();
    expect(
      find.text(_l10n.markupFailure(const MarkupNoteEmpty())),
      findsOneWidget,
    );
    await tester.enterText(find.byType(EditableText), 'Check the date');
    await tester.tap(find.text(_l10n.markupNoteSave));
    await tester.pumpAndSettle();
    final made = repository.of(_page).single;
    expect(made.note, 'Check the date');
    expect(made.at!.x, closeTo(0.25, 0.02));
    expect(made.at!.y, closeTo(0.75, 0.02));

    await tester.tapAt(_spot(tester, 0.25, 0.75));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Check the year');
    await tester.tap(find.text(_l10n.markupNoteSave));
    await tester.pumpAndSettle();
    expect(repository.of(_page).single.note, 'Check the year');
  });

  testWidgets('removing a marking can be undone, and so can drawing one', (
    tester,
  ) async {
    final repository = MemoryMarkupRepository(
      pages: {
        _page: [_highlight],
      },
    );
    await _open(tester, repository);
    await _choose(tester, _l10n.markupRemove);
    await tester.tapAt(_spot(tester, 0.45, 0.3));
    await tester.pumpAndSettle();
    expect(repository.of(_page), isEmpty);
    await _choose(tester, _l10n.markupUndo);
    expect(repository.of(_page).single.points, _highlight.points);

    await _choose(tester, _l10n.markupPen);
    await tester.dragFrom(_spot(tester, 0.3, 0.6), const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(repository.of(_page), hasLength(2));
    await _choose(tester, _l10n.markupUndo);
    expect(repository.of(_page).single.kind, MarkingKind.highlight);
  });

  testWidgets('a marking picked from the list is nudged and deleted by '
      'buttons, without drawing', (tester) async {
    final repository = MemoryMarkupRepository(
      pages: {
        _page: [_highlight, _note],
      },
    );
    await _open(tester, repository);
    await tester.tap(find.text(_l10n.markupList));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.markLabel(_note)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel(_l10n.markupNudgeUp));
    await tester.tap(find.bySemanticsLabel(_l10n.markupNudgeUp));
    await tester.pumpAndSettle();
    final moved = repository.of(_page).last.at!;
    expect(moved.y, closeTo(0.8 - markNudge, 1e-9));
    expect(moved.x, 0.5);
    await tester.tap(find.bySemanticsLabel(_l10n.markupDelete));
    await tester.pumpAndSettle();
    expect(repository.of(_page).single.id, _highlight.id);

    await tester.tap(find.text(_l10n.markupList));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.markupNoteAtCentre));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Middle');
    await tester.tap(find.text(_l10n.markupNoteSave));
    await tester.pumpAndSettle();
    expect(repository.of(_page).last.at, (x: 0.5, y: 0.5));
  });

  testWidgets('every marking is named for a screen reader by kind, colour '
      'and the first words of its note', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(
      tester,
      MemoryMarkupRepository(
        pages: {
          _page: [_highlight, _note],
        },
      ),
    );
    expect(
      find.bySemanticsLabel(
        _l10n.markupHighlightLabel(_l10n.markupColourYellow),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        _l10n.markupNoteLabel(
          _l10n.markupColourInk,
          'Ask about the deposit before signing',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('hidden markings are not drawn on and stay stored', (
    tester,
  ) async {
    final repository = MemoryMarkupRepository(
      pages: {
        _page: [_highlight],
      },
    );
    await _open(tester, repository);
    await _choose(tester, _l10n.markupHide);
    expect(find.text(_l10n.markupHintHidden), findsOneWidget);
    await tester.dragFrom(_spot(tester, 0.2, 0.5), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(repository.of(_page).single.id, _highlight.id);
  });

  testWidgets('a refused marking is explained and the page stays usable', (
    tester,
  ) async {
    final repository = MemoryMarkupRepository()
      ..failure = const MarkupTooMany();
    await _open(tester, repository);
    await tester.dragFrom(_spot(tester, 0.2, 0.5), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.markupTooMany(maxMarkings)), findsOneWidget);
    expect(find.byType(MarkupCanvas), findsOneWidget);
  });

  testWidgets('a page that cannot be opened says so', (tester) async {
    await _open(
      tester,
      MemoryMarkupRepository(pageFailure: const MarkupPageMissing()),
    );
    expect(find.text(_l10n.markupPageMissing), findsOneWidget);
    expect(find.byType(MarkupCanvas), findsNothing);
  });

  testWidgets('the tools fit in dark, right-to-left, doubled text', (
    tester,
  ) async {
    await _open(
      tester,
      MemoryMarkupRepository(
        pages: {
          _page: [_highlight, _note],
        },
      ),
      stressed: true,
    );
    expect(tester.takeException(), isNull);
    await _choose(tester, _l10n.markupMove);
    await tester.tapAt(_spot(tester, 0.5, 0.8));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(_l10n.markupEdit), findsOneWidget);
  });
}
