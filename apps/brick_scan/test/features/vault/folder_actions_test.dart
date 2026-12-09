import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/data/memory_capture_repository.dart';
import 'package:brick_scan/features/vault/data/memory_vault_repository.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/vault_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

ScanFolder _folder(String id, String name) =>
    ScanFolder(id: id, name: name, createdAt: DateTime.utc(2026));

Future<MemoryVaultRepository> _pump(
  WidgetTester tester,
  List<ScanFolder> folders,
) async {
  final repository = MemoryVaultRepository(folders: folders);
  final captures = MemoryCaptureRepository();
  await tester.pumpWidget(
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
  await tester.pumpAndSettle();
  return repository;
}

Future<void> _choose(WidgetTester tester, String folder, String action) async {
  await tester.tap(find.widgetWithText(BrickListItem, folder));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

Future<void> _rename(WidgetTester tester, String from, String to) async {
  await _choose(tester, from, _l10n.vaultRename);
  await tester.enterText(find.byType(BrickInput), to);
  await tester.tap(find.text(_l10n.vaultSave));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the rename sheet starts from the current name', (tester) async {
    await _pump(tester, [_folder('a', 'Receipts')]);
    await _choose(tester, 'Receipts', _l10n.vaultRename);
    final input = tester.widget<BrickInput>(find.byType(BrickInput));
    expect(input.controller?.text, 'Receipts');
  });

  testWidgets('a renamed folder is listed under its new name', (tester) async {
    await _pump(tester, [_folder('a', 'Receipts')]);
    await _rename(tester, 'Receipts', 'Bills');
    expect(find.widgetWithText(BrickListItem, 'Bills'), findsOneWidget);
    expect(find.text('Receipts'), findsNothing);
    expect(find.byType(BrickInput), findsNothing);
  });

  testWidgets('renaming to a taken name keeps the sheet open and the name', (
    tester,
  ) async {
    await _pump(tester, [_folder('a', 'Receipts'), _folder('b', 'Taxes')]);
    await _rename(tester, 'Receipts', 'taxes');
    expect(find.text(_l10n.vaultFailureInvalidName), findsOneWidget);
    expect(find.widgetWithText(BrickListItem, 'Receipts'), findsOneWidget);
  });

  testWidgets('renaming a folder that is already gone says so and drops it', (
    tester,
  ) async {
    final repository = await _pump(tester, [
      _folder('a', 'Receipts'),
      _folder('b', 'Taxes'),
    ]);
    await _choose(tester, 'Receipts', _l10n.vaultRename);
    await repository.deleteFolder('a', FolderDocuments.moveOut);
    await tester.enterText(find.byType(BrickInput), 'Bills');
    await tester.tap(find.text(_l10n.vaultSave));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultFailureFolderNotFound), findsOneWidget);
    expect(find.widgetWithText(BrickListItem, 'Receipts'), findsNothing);
  });

  testWidgets('deleting names the folder before anything is removed', (
    tester,
  ) async {
    await _pump(tester, [_folder('a', 'Receipts')]);
    await _choose(tester, 'Receipts', _l10n.vaultDelete);
    expect(
      find.text(_l10n.vaultDeleteFolderMessage('Receipts')),
      findsOneWidget,
    );
    expect(find.widgetWithText(BrickListItem, 'Receipts'), findsOneWidget);
  });

  testWidgets('keeping the folder closes the sheet and changes nothing', (
    tester,
  ) async {
    await _pump(tester, [_folder('a', 'Receipts')]);
    await _choose(tester, 'Receipts', _l10n.vaultDelete);
    await tester.tap(find.text(_l10n.vaultKeepFolder));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultDeleteFolderTitle), findsNothing);
    expect(find.widgetWithText(BrickListItem, 'Receipts'), findsOneWidget);
  });

  testWidgets('confirming removes only that folder', (tester) async {
    await _pump(tester, [_folder('a', 'Receipts'), _folder('b', 'Taxes')]);
    await _choose(tester, 'Receipts', _l10n.vaultDelete);
    await tester.tap(find.text(_l10n.vaultDeleteFolderConfirm));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultDeleteFolderTitle), findsNothing);
    expect(find.text('Receipts'), findsNothing);
    expect(find.widgetWithText(BrickListItem, 'Taxes'), findsOneWidget);
  });

  testWidgets('deleting the last folder brings back the empty state', (
    tester,
  ) async {
    await _pump(tester, [_folder('a', 'Receipts')]);
    await _choose(tester, 'Receipts', _l10n.vaultDelete);
    await tester.tap(find.text(_l10n.vaultDeleteFolderConfirm));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultEmptyTitle), findsOneWidget);
  });

  testWidgets('deleting a folder that is already gone is explained', (
    tester,
  ) async {
    final repository = await _pump(tester, [_folder('a', 'Receipts')]);
    await _choose(tester, 'Receipts', _l10n.vaultDelete);
    await repository.deleteFolder('a', FolderDocuments.moveOut);
    await tester.tap(find.text(_l10n.vaultDeleteFolderConfirm));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.vaultFailureFolderNotFound), findsOneWidget);
  });
}
