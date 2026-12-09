import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/data/combine_providers.dart';
import 'package:brick_scan/features/combine/data/memory_combine_repository.dart';
import 'package:brick_scan/features/combine/presentation/merge_sheet.dart';
import 'package:brick_scan/features/combine/presentation/split_sheet.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/unlock/data/store_unavailable_unlock_store.dart';
import 'package:brick_scan/features/unlock/data/unlock_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

Future<ScanDocument> _add(
  MemoryDocumentRepository documents,
  String title,
) async {
  final created = await documents.createFromImages(
    folderId: null,
    title: title,
    imagePaths: ['/$title-1.png', '/$title-2.png', '/$title-3.png'],
  );
  return (created as Ok<ScanDocument, Object>).value;
}

Future<void> _open(
  WidgetTester tester, {
  required LifetimeUnlockStore store,
  required MemoryCombineRepository combine,
  required MemoryDocumentRepository documents,
  required Future<void> Function(BuildContext context) show,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        lifetimeUnlockStoreProvider.overrideWithValue(store),
        combineRepositoryProvider.overrideWithValue(combine),
        documentRepositoryProvider.overrideWithValue(documents),
      ],
      child: MaterialApp(
        theme: BrickTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => BrickScaffold(
            body: BrickButton(label: 'open', onPressed: () => show(context)),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a locked merge offers the unlock and merges nothing', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final lease = await _add(documents, 'Lease');
    final combine = MemoryCombineRepository();
    await _open(
      tester,
      store: const StoreUnavailableUnlockStore(),
      combine: combine,
      documents: documents,
      show: (context) => MergeSheet.show(context, lease),
    );
    expect(find.text(_l10n.mergeAction), findsNothing);
    await tester.tap(find.text(_l10n.unlockBuy));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.unlockStoreUnavailable), findsOneWidget);
    expect(combine.merges, isEmpty);
  });

  testWidgets('buying the unlock opens the merge in place', (tester) async {
    final documents = MemoryDocumentRepository();
    final lease = await _add(documents, 'Lease');
    await _open(
      tester,
      store: MemoryLifetimeUnlockStore(),
      combine: MemoryCombineRepository(),
      documents: documents,
      show: (context) => MergeSheet.show(context, lease),
    );
    await tester.tap(find.text(_l10n.unlockBuy));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.mergeAction), findsOneWidget);
  });

  testWidgets('scans merge after this one in the order they were picked', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final lease = await _add(documents, 'Lease');
    final deposit = await _add(documents, 'Deposit');
    final keys = await _add(documents, 'Keys');
    final combine = MemoryCombineRepository();
    await _open(
      tester,
      store: MemoryLifetimeUnlockStore(unlocked: true),
      combine: combine,
      documents: documents,
      show: (context) => MergeSheet.show(context, lease),
    );
    await tester.tap(find.text('Keys'));
    await tester.pump();
    await tester.tap(find.text('Deposit'));
    await tester.pump();
    await tester.tap(find.text(_l10n.mergeAction));
    await tester.pumpAndSettle();
    expect(combine.merges.single.documentIds, [lease.id, keys.id, deposit.id]);
    expect(combine.merges.single.title, _l10n.mergeDefaultTitle('Lease'));
    expect(find.text(_l10n.mergeTitle), findsNothing);
  });

  testWidgets('a bad range is explained and a good one names each part', (
    tester,
  ) async {
    final documents = MemoryDocumentRepository();
    final lease = await _add(documents, 'Lease');
    final combine = MemoryCombineRepository();
    await _open(
      tester,
      store: MemoryLifetimeUnlockStore(unlocked: true),
      combine: combine,
      documents: documents,
      show: (context) => SplitSheet.show(context, lease),
    );
    await tester.enterText(find.byType(TextField), '2-9');
    await tester.tap(find.text(_l10n.splitAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.combineInvalidRange), findsOneWidget);
    expect(combine.splits, isEmpty);
    await tester.enterText(find.byType(TextField), '1-2, 3');
    await tester.tap(find.text(_l10n.splitAction));
    await tester.pumpAndSettle();
    final parts = combine.splits.single.parts;
    expect(parts.map((p) => p.range), [
      (first: 1, last: 2),
      (first: 3, last: 3),
    ]);
    expect(parts.map((p) => p.title), [
      _l10n.splitPartTitle('Lease', 1),
      _l10n.splitPartTitle('Lease', 2),
    ]);
  });
}
