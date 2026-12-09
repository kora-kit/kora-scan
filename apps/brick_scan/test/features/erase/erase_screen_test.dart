import 'package:brick_scan/features/erase/data/erase_providers.dart';
import 'package:brick_scan/features/erase/data/memory_erase_repository.dart';
import 'package:brick_scan/features/erase/domain/erase_failure.dart';
import 'package:brick_scan/features/erase/domain/erase_stroke.dart';
import 'package:brick_scan/features/erase/presentation/erase_canvas.dart';
import 'package:brick_scan/features/erase/presentation/erase_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();
const _page = 'page-1';

Future<void> _open(
  WidgetTester tester,
  MemoryEraseRepository repository, {
  bool stressed = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [eraseRepositoryProvider.overrideWithValue(repository)],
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
        home: const EraseScreen(pageId: _page),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Offset _spot(WidgetTester tester, double x, double y) {
  final page = tester.getRect(find.bySemanticsLabel(_l10n.erasePageLabel));
  return Offset(page.left + page.width * x, page.top + page.height * y);
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).first);
  await tester.tap(find.text(label).first);
  await tester.pumpAndSettle();
}

Future<void> _pressIcon(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.bySemanticsLabel(label));
  await tester.tap(find.bySemanticsLabel(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('leaving with painted strokes asks, and apply keeps them', (
    tester,
  ) async {
    final repository = MemoryEraseRepository();
    await _open(tester, repository);
    await tester.dragFrom(_spot(tester, 0.3, 0.5), const Offset(40, 0));
    await tester.pumpAndSettle();
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pumpAndSettle();
    expect(find.text(_l10n.editingDiscardTitle), findsOneWidget);
    expect(repository.saved, isEmpty);
    await _press(tester, _l10n.editingApplyChanges);
    expect(repository.saved[_page], hasLength(1));
  });

  testWidgets('painting, applying and keeping stores the painted strokes', (
    tester,
  ) async {
    final repository = MemoryEraseRepository();
    await _open(tester, repository);
    await _press(tester, _l10n.eraseBrushLarge);
    await tester.dragFrom(_spot(tester, 0.3, 0.5), const Offset(40, 0));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.eraseApply);
    expect(find.text(_l10n.eraseAppliedHint), findsOneWidget);
    expect(repository.saved, isEmpty);
    final tried = repository.previews.last.single;
    expect(tried.width, eraseBrushes[2]);
    expect(tried.points.last.x, greaterThan(tried.points.first.x));
    await _press(tester, _l10n.eraseKeep);
    expect(repository.saved[_page]!.single.points, tried.points);
  });

  testWidgets('unpaint and undo shrink the mask before anything is applied', (
    tester,
  ) async {
    final repository = MemoryEraseRepository();
    await _open(tester, repository);
    await tester.tapAt(_spot(tester, 0.3, 0.3));
    await tester.tapAt(_spot(tester, 0.7, 0.7));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.eraseUnpaint);
    await tester.tapAt(_spot(tester, 0.3, 0.3));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.eraseApply);
    final left = repository.previews.last.single.points.single;
    expect(left.x, greaterThan(0.5));
    await _press(tester, _l10n.eraseRepaint);
    await _press(tester, _l10n.eraseUndo);
    await _press(tester, _l10n.eraseApply);
    expect(repository.previews.last, hasLength(2));
  });

  testWidgets('earlier strokes come back and can all be cleared', (
    tester,
  ) async {
    final repository = MemoryEraseRepository(
      saved: {
        _page: const [
          EraseStroke(width: 0.06, points: [(x: 0.2, y: 0.2)]),
        ],
      },
    );
    await _open(tester, repository);
    await _press(tester, _l10n.eraseClear);
    await _press(tester, _l10n.eraseApply);
    await _press(tester, _l10n.eraseKeep);
    expect(repository.saved[_page], isEmpty);
  });

  testWidgets('a box is placed and sized with buttons alone', (tester) async {
    final repository = MemoryEraseRepository();
    await _open(tester, repository);
    await _press(tester, _l10n.eraseAddBox);
    await _pressIcon(tester, _l10n.eraseBoxRight);
    await _pressIcon(tester, _l10n.eraseBoxUp);
    await _pressIcon(tester, _l10n.eraseBoxWider);
    await _pressIcon(tester, _l10n.eraseBoxTaller);
    await _press(tester, _l10n.eraseApply);
    await _press(tester, _l10n.eraseKeep);
    final box = repository.saved[_page]!.single;
    final first = EraseStroke.box();
    expect(box.width, closeTo(first.width + eraseNudge, 1e-9));
    expect(
      box.points.last.x - box.points.first.x,
      closeTo(eraseBoxLength + eraseNudge * 2, 1e-9),
    );
    expect(
      (box.points.first.x + box.points.last.x) / 2,
      closeTo(0.5 + eraseNudge, 1e-9),
    );
    expect(box.points.first.y, closeTo(0.5 - eraseNudge, 1e-9));
  });

  testWidgets('a refused erase is explained and the painting stays', (
    tester,
  ) async {
    final repository = MemoryEraseRepository();
    await _open(tester, repository);
    await tester.tapAt(_spot(tester, 0.5, 0.5));
    await tester.pumpAndSettle();
    repository.failure = const EraseTooLarge();
    await _press(tester, _l10n.eraseApply);
    expect(find.text(_l10n.eraseTooLarge), findsOneWidget);
    expect(find.text(_l10n.eraseApply), findsOneWidget);
    repository.failure = null;
    await _press(tester, _l10n.eraseApply);
    expect(repository.previews.last, hasLength(1));
  });

  testWidgets('a page that cannot be erased says so', (tester) async {
    await _open(
      tester,
      MemoryEraseRepository(pageFailure: const EraseNotScanned()),
    );
    expect(find.text(_l10n.eraseNotScanned), findsOneWidget);
    expect(find.byType(EraseCanvas), findsNothing);
  });

  testWidgets('the tools fit in dark, right-to-left, doubled text', (
    tester,
  ) async {
    await _open(tester, MemoryEraseRepository(), stressed: true);
    expect(tester.takeException(), isNull);
    await _press(tester, _l10n.eraseAddBox);
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(_l10n.eraseBoxWider), findsOneWidget);
  });
}
