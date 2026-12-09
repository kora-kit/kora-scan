import 'dart:typed_data';

import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/features/archive/data/archive_providers.dart';
import 'package:brick_scan/features/archive/data/memory_archive_repository.dart';
import 'package:brick_scan/features/archive/domain/archive_failure.dart';
import 'package:brick_scan/features/archive/domain/archive_file_source.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/data/memory_library_preferences.dart';
import 'package:brick_scan/features/settings/presentation/settings_screen.dart';
import 'package:brick_scan/features/trash/data/memory_trash_repository.dart';
import 'package:brick_scan/features/trash/data/trash_providers.dart';
import 'package:brick_scan/features/vault/data/memory_vault_repository.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();
final _now = DateTime.utc(2026, 12, 9, 12);

class _Target implements ExportTarget {
  final shared = <String>[];
  final released = <String>[];

  @override
  Future<String> reserveFolder() async => '/tmp/out';

  @override
  Future<ShareOutcome> share(
    List<String> paths, {
    required String mimeType,
  }) async {
    shared.addAll(paths);
    return ShareOutcome.sent;
  }

  @override
  Future<SaveOutcome> save(
    List<String> paths, {
    required String mimeType,
  }) async => const SaveDismissed();

  @override
  Future<Uint8List> read(String path) async => Uint8List(0);

  @override
  Future<void> release(String folder) async => released.add(folder);
}

class _Source implements ArchiveFileSource {
  new(this.path);

  final String? path;
  int discarded = 0;

  @override
  Future<String?> pickArchive() async => path;

  @override
  Future<void> discardPicked() async => discarded++;
}

Future<void> _pump(
  WidgetTester tester, {
  required MemoryArchiveRepository archive,
  _Target? target,
  _Source? source,
  bool stressed = false,
  MemoryLibraryPreferences? preferences,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        archiveRepositoryProvider.overrideWithValue(archive),
        libraryPreferencesProvider.overrideWithValue(
          preferences ?? MemoryLibraryPreferences(),
        ),
        trashRepositoryProvider.overrideWithValue(MemoryTrashRepository()),
        archiveFileSourceProvider.overrideWithValue(source ?? _Source(null)),
        exportTargetProvider.overrideWithValue(target ?? _Target()),
        clockProvider.overrideWithValue(() => _now),
        vaultRepositoryProvider.overrideWithValue(
          MemoryVaultRepository(
            folders: [ScanFolder(id: 'f1', name: 'Taxes', createdAt: _now)],
          ),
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
        home: const SettingsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('exporting warns it is unencrypted and shares the archive', (
    tester,
  ) async {
    final archive = MemoryArchiveRepository();
    final target = _Target();
    await _pump(tester, archive: archive, target: target);
    await tester.tap(find.text(_l10n.archiveExportTitle));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.archiveNotEncrypted), findsOneWidget);
    await tester.tap(find.text(_l10n.archiveExportAction));
    await tester.pumpAndSettle();
    final export = archive.exported.single;
    expect(export.scope.folderIds, isNull);
    expect(export.scope.includeUnfiled, isTrue);
    expect(export.destination, endsWith('.brickscan.zip'));
    expect(target.shared, [export.destination]);
    expect(target.released, ['/tmp/out']);
    expect(find.text(_l10n.archiveExported(2)), findsOneWidget);
  });

  testWidgets('choosing folders exports only the ticked ones', (tester) async {
    final archive = MemoryArchiveRepository();
    await _pump(tester, archive: archive);
    await tester.tap(find.text(_l10n.archiveExportTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.archiveChooseFolders));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Taxes'));
    await tester.pump();
    await tester.tap(find.text(_l10n.archiveExportAction));
    await tester.pumpAndSettle();
    final scope = archive.exported.single.scope;
    expect(scope.folderIds, ['f1']);
    expect(scope.includeUnfiled, isFalse);
  });

  testWidgets('an archive is described before anything is imported', (
    tester,
  ) async {
    final archive = MemoryArchiveRepository(
      contents: (
        counts: (folders: 2, documents: 5, pages: 9, signatures: 1),
        writer: 'Brick Scan 0.1.0',
        created: _now,
      ),
    );
    final source = _Source('/picked/all.brickscan.zip');
    await _pump(tester, archive: archive, source: source);
    await tester.tap(find.text(_l10n.archiveImportTitle));
    await tester.pumpAndSettle();
    expect(
      find.text(
        _l10n.archiveReviewMessage(5, 9, 2, _now.toLocal(), 'Brick Scan 0.1.0'),
      ),
      findsOneWidget,
    );
    expect(archive.imported, isEmpty);
    await tester.tap(find.text(_l10n.archiveImportAction));
    await tester.pumpAndSettle();
    expect(archive.imported, ['/picked/all.brickscan.zip']);
    expect(find.text(_l10n.archiveImported(5, 0)), findsOneWidget);
    expect(source.discarded, 1);
  });

  testWidgets('a newer archive is refused with a reason', (tester) async {
    final archive = MemoryArchiveRepository(
      contents: (
        counts: (folders: 0, documents: 1, pages: 1, signatures: 0),
        writer: 'Brick Scan 9.0.0',
        created: _now,
      ),
      failure: const ArchiveNewerVersion(),
    );
    await _pump(tester, archive: archive, source: _Source('/picked/new.zip'));
    await tester.tap(find.text(_l10n.archiveImportTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.archiveImportAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.archiveNewerVersion), findsOneWidget);
  });

  testWidgets('settings fit at double text size, right to left, dark', (
    tester,
  ) async {
    await _pump(tester, archive: MemoryArchiveRepository(), stressed: true);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text(_l10n.archiveExportTitle), 200);
    expect(tester.takeException(), isNull);
    expect(find.text(_l10n.archiveExportTitle), findsOneWidget);
  });

  testWidgets('turning off automatic reading is remembered', (tester) async {
    final preferences = MemoryLibraryPreferences();
    await _pump(
      tester,
      archive: MemoryArchiveRepository(),
      preferences: preferences,
    );
    expect(find.text(_l10n.libraryReadAutomaticallyOn), findsOneWidget);
    await tester.tap(find.text(_l10n.libraryReadAutomatically));
    await tester.pumpAndSettle();
    expect(await preferences.readsAutomatically(), isFalse);
    expect(find.text(_l10n.libraryReadAutomaticallyOff), findsOneWidget);
  });
}
