import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/data/memory_capture_repository.dart';
import 'package:brick_scan/features/vault/data/memory_vault_repository.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/vault_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

Future<void> _pump(
  WidgetTester tester,
  MemoryVaultRepository repository, {
  MemoryCaptureRepository? capturing,
}) {
  final captures = capturing ?? MemoryCaptureRepository();
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        vaultRepositoryProvider.overrideWithValue(repository),
        captureRepositoryProvider.overrideWithValue(captures),
      ],
      child: MaterialApp(
        theme: BrickTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const VaultScreen(),
      ),
    ),
  );
}

Future<void> _create(WidgetTester tester, String name) async {
  await tester.tap(find.bySemanticsLabel(_l10n.vaultNewFolder));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(BrickInput), name);
  await tester.tap(find.text(_l10n.vaultCreate));
  await tester.pumpAndSettle();
}

Finder _pill(String name) => find.descendant(
  of: find.byType(BrickPillBar<String?>),
  matching: find.text(name),
);

void main() {
  testWidgets('an unfinished scan left by a closed app is offered for review', (
    tester,
  ) async {
    final captures = MemoryCaptureRepository();
    for (final path in ['/a.jpg', '/b.jpg']) {
      await captures.store(path, folderId: null);
    }
    await _pump(tester, MemoryVaultRepository(), capturing: captures);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.captureUnfinished(2)), findsOneWidget);
    expect(find.text(_l10n.captureReview), findsOneWidget);
  });

  testWidgets('with no unfinished scan no review is offered', (tester) async {
    await _pump(tester, MemoryVaultRepository());
    await tester.pumpAndSettle();
    expect(find.text(_l10n.captureReview), findsNothing);
  });

  testWidgets('with no folders the empty state is shown', (tester) async {
    await _pump(tester, MemoryVaultRepository());
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultEmptyTitle), findsOneWidget);
  });

  testWidgets(
    'a created folder replaces the empty state and closes the sheet',
    (tester) async {
      await _pump(tester, MemoryVaultRepository());
      await tester.pumpAndSettle();
      await _create(tester, 'Receipts');
      expect(find.text('Receipts'), findsOneWidget);
      expect(find.text(_l10n.vaultEmptyTitle), findsNothing);
      expect(find.byType(BrickInput), findsNothing);
    },
  );

  testWidgets('a duplicate name keeps the sheet open with an explanation', (
    tester,
  ) async {
    await _pump(tester, MemoryVaultRepository());
    await tester.pumpAndSettle();
    await _create(tester, 'Receipts');
    await _create(tester, 'receipts');
    expect(find.byType(BrickInput), findsOneWidget);
    expect(find.text(_l10n.vaultFailureInvalidName), findsOneWidget);
    expect(_pill('Receipts'), findsOneWidget);
  });

  testWidgets('each folder becomes a pill and the actions stay reachable', (
    tester,
  ) async {
    await _pump(tester, MemoryVaultRepository());
    await tester.pumpAndSettle();
    await _create(tester, 'Receipts');
    await _create(tester, 'Taxes');
    expect(_pill('Receipts'), findsOneWidget);
    expect(_pill('Taxes'), findsOneWidget);
    for (final label in [
      _l10n.vaultUnfiled,
      _l10n.trashOpen,
      _l10n.settingsOpen,
      _l10n.vaultSearchHint,
      _l10n.vaultScanDocument,
    ]) {
      expect(find.bySemanticsLabel(label), findsWidgets);
    }
  });

  testWidgets('a load failure is explained and retry recovers', (tester) async {
    final repository = MemoryVaultRepository(loadFailure: const VaultLocked());
    await _pump(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultFailureLocked), findsOneWidget);
    repository.loadFailure = null;
    await tester.tap(find.text(_l10n.vaultRetry));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultEmptyTitle), findsOneWidget);
  });
}
