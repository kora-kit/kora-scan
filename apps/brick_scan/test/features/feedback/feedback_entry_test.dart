import 'dart:typed_data';

import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/archive/data/archive_providers.dart';
import 'package:brick_scan/features/archive/data/memory_archive_repository.dart';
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
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

class _Target implements ExportTarget {
  @override
  Future<String> reserveFolder() async => '/tmp/out';

  @override
  Future<ShareOutcome> share(
    List<String> paths, {
    required String mimeType,
  }) async => ShareOutcome.dismissed;

  @override
  Future<SaveOutcome> save(
    List<String> paths, {
    required String mimeType,
  }) async => const SaveDismissed();

  @override
  Future<Uint8List> read(String path) async => Uint8List(0);

  @override
  Future<void> release(String folder) async {}
}

class _Source implements ArchiveFileSource {
  @override
  Future<String?> pickArchive() async => null;

  @override
  Future<void> discardPicked() async {}
}

void main() {
  testWidgets('the settings row opens the feedback page', (tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.settings,
      routes: [
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen(),
        ),
        ...feedbackRoutes,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          archiveRepositoryProvider.overrideWithValue(
            MemoryArchiveRepository(),
          ),
          libraryPreferencesProvider.overrideWithValue(
            MemoryLibraryPreferences(),
          ),
          trashRepositoryProvider.overrideWithValue(MemoryTrashRepository()),
          archiveFileSourceProvider.overrideWithValue(_Source()),
          exportTargetProvider.overrideWithValue(_Target()),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 9)),
          vaultRepositoryProvider.overrideWithValue(MemoryVaultRepository()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: BrickTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = find.text(_l10n.feedbackTitle);
    await tester.scrollUntilVisible(row, 200);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.feedbackRowHint), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.feedbackCheck), findsOneWidget);
    expect(find.text(_l10n.feedbackKindLabel), findsOneWidget);
  });
}
