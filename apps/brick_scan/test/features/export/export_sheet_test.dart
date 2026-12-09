import 'dart:async';

import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

class _Target implements ExportTarget {
  final shared = <(List<String>, String)>[];
  final released = <String>[];

  @override
  Future<String> reserveFolder() async => '/private';

  @override
  Future<void> share(List<String> paths, {required String mimeType}) async =>
      shared.add((paths, mimeType));

  @override
  Future<void> release(String folder) async => released.add(folder);
}

final _document = ScanDocument(
  id: 'd1',
  folderId: null,
  title: 'Lease: 2026',
  pageCount: 3,
  changedAt: DateTime.utc(2026),
);

Future<void> _open(
  WidgetTester tester,
  MemoryExportRepository repository,
  _Target target, {
  Locale locale = const Locale('en', 'GB'),
  bool stressed = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exportRepositoryProvider.overrideWithValue(repository),
        exportTargetProvider.overrideWithValue(target),
      ],
      child: MaterialApp(
        locale: locale,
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
        supportedLocales: const [Locale('en', 'GB'), Locale('en', 'US')],
        home: Builder(
          builder: (context) => BrickScaffold(
            body: BrickButton(
              label: 'open',
              onPressed: () => ExportSheet.show(context, _document),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'an export is shared as a PDF named from the title, then removed',
    (tester) async {
      final repository = MemoryExportRepository(pageCount: 3);
      final target = _Target();
      await _open(tester, repository, target);
      await tester.tap(find.text(_l10n.exportPaperLetter));
      await tester.tap(find.text(_l10n.exportAction));
      await tester.pumpAndSettle();
      expect(repository.exports.single.paper, ExportPaper.letter);
      expect(target.shared.single.$1, ['/private/Lease 2026.pdf']);
      expect(target.shared.single.$2, 'application/pdf');
      expect(target.released, ['/private']);
      expect(find.text(_l10n.exportTitle), findsNothing);
    },
  );

  testWidgets('images are shared as one file per page in the chosen format', (
    tester,
  ) async {
    final repository = MemoryExportRepository(pageCount: 2);
    final target = _Target();
    await _open(tester, repository, target);
    await tester.tap(find.text(_l10n.exportKindImages));
    await tester.pump();
    await tester.tap(find.text(_l10n.exportFormatPng));
    await tester.tap(find.text(_l10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.imageExports.single.format, ImageFileFormat.png);
    expect(target.shared.single.$1, [
      '/private/Lease 2026 1.png',
      '/private/Lease 2026 2.png',
    ]);
    expect(target.shared.single.$2, 'image/png');
    expect(target.released, ['/private']);
  });

  testWidgets('the paper defaults to the region of the device', (tester) async {
    final repository = MemoryExportRepository();
    await _open(
      tester,
      repository,
      _Target(),
      locale: const Locale('en', 'US'),
    );
    await tester.tap(find.text(_l10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.exports.single.paper, ExportPaper.letter);
  });

  testWidgets('progress is shown and stopping shares nothing', (tester) async {
    final repository = MemoryExportRepository(pageCount: 4)
      ..gate = Completer<void>();
    final target = _Target();
    await _open(tester, repository, target);
    await tester.tap(find.text(_l10n.exportAction));
    await tester.pump();
    await tester.pump();
    repository.report(1);
    await tester.pump();
    expect(find.text(_l10n.exportPagesDone(1, 4)), findsOneWidget);
    await tester.tap(find.text(_l10n.exportCancel));
    await tester.pumpAndSettle();
    expect(target.shared, isEmpty);
    expect(target.released, hasLength(1));
    expect(find.text(_l10n.exportAction), findsOneWidget);
  });

  testWidgets('a failed export explains itself and shares nothing', (
    tester,
  ) async {
    final repository = MemoryExportRepository(
      failure: const ExportNotWritten(),
    );
    final target = _Target();
    await _open(tester, repository, target);
    await tester.tap(find.text(_l10n.exportAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.exportFailureNotWritten), findsOneWidget);
    expect(target.shared, isEmpty);
    expect(target.released, hasLength(1));
  });

  testWidgets('the sheet fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    await _open(tester, MemoryExportRepository(), _Target(), stressed: true);
    expect(find.text(_l10n.exportAction), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
