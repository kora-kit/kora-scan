import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/trash/data/memory_trash_repository.dart';
import 'package:brick_scan/features/trash/data/trash_providers.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';
import 'package:brick_scan/features/trash/domain/trash_repository.dart';
import 'package:brick_scan/features/trash/presentation/trash_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

DeletedScan _deleted(String id, String title, int daysLeft, {String? folder}) =>
    (
      document: ScanDocument(
        id: id,
        folderId: folder,
        title: title,
        pageCount: 1,
        changedAt: DateTime.utc(2026, 12, 9),
      ),
      daysLeft: daysLeft,
    );

Future<void> _pump(
  WidgetTester tester,
  TrashRepository repository, {
  bool stressed = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [trashRepositoryProvider.overrideWithValue(repository)],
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
        home: const TrashScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Broken implements TrashRepository {
  @override
  Future<Result<List<DeletedScan>, TrashFailure>> list() async =>
      const Err(TrashUnexpected('storage.io'));

  @override
  Future<Result<int, TrashFailure>> empty() async => const Ok(0);

  @override
  Future<Result<int, TrashFailure>> remove(String id) async => const Ok(0);

  @override
  Future<Result<RestoredScan, TrashFailure>> restore(String id) async =>
      const Err(TrashNotFound());
}

void main() {
  testWidgets('nothing deleted says how long scans are kept', (tester) async {
    await _pump(tester, MemoryTrashRepository());
    expect(find.text(_l10n.trashEmptyTitle), findsOneWidget);
    expect(find.text(_l10n.trashEmptyMessage(keepDeletedDays)), findsOneWidget);
    expect(find.text(_l10n.trashEmptyAction), findsNothing);
  });

  testWidgets('each deleted scan shows the days it has left', (tester) async {
    await _pump(
      tester,
      MemoryTrashRepository(
        deleted: [_deleted('a', 'Lease', 29), _deleted('b', 'Receipt', 1)],
      ),
    );
    expect(find.text(_l10n.trashDaysLeft(29)), findsOneWidget);
    expect(find.text(_l10n.trashDaysLeft(1)), findsOneWidget);
  });

  testWidgets('restoring a scan whose folder is gone says where it went', (
    tester,
  ) async {
    final repository = MemoryTrashRepository(
      deleted: [_deleted('a', 'Lease', 20, folder: 'gone')],
    );
    await _pump(tester, repository);
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.trashRestore));
    await tester.pumpAndSettle();
    expect(repository.restored, ['a']);
    expect(find.text(_l10n.trashRestoredUnfiled('Lease')), findsOneWidget);
    expect(find.text(_l10n.trashEmptyTitle), findsOneWidget);
  });

  testWidgets('deleting for good asks first and keeps the scan on keep', (
    tester,
  ) async {
    await _pump(
      tester,
      MemoryTrashRepository(deleted: [_deleted('a', 'Lease', 20)]),
    );
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.trashRemove));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.trashRemoveMessage('Lease')), findsOneWidget);
    await tester.tap(find.text(_l10n.trashKeep));
    await tester.pumpAndSettle();
    expect(find.text('Lease'), findsOneWidget);
  });

  testWidgets('emptying after confirming removes every scan', (tester) async {
    await _pump(
      tester,
      MemoryTrashRepository(
        deleted: [_deleted('a', 'Lease', 20), _deleted('b', 'Receipt', 3)],
      ),
    );
    await tester.tap(find.text(_l10n.trashEmptyAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.trashEmptyConfirm));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.trashEmptyTitle), findsOneWidget);
  });

  testWidgets('a failed load is explained with a way to try again', (
    tester,
  ) async {
    await _pump(tester, _Broken());
    expect(find.text(_l10n.trashFailureUnexpected('storage.io')), findsOne);
    expect(find.text(_l10n.trashRetry), findsOneWidget);
  });

  testWidgets('the list fits at double text size, right to left, dark', (
    tester,
  ) async {
    await _pump(
      tester,
      MemoryTrashRepository(
        deleted: [_deleted('a', 'A long title for a lease agreement', 12)],
      ),
      stressed: true,
    );
    expect(tester.takeException(), isNull);
    expect(find.text(_l10n.trashDaysLeft(12)), findsOneWidget);
  });
}
