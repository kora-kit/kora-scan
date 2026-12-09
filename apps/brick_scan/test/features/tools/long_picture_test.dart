import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/long_picture/data/long_picture_providers.dart';
import 'package:brick_scan/features/long_picture/data/memory_long_picture_repository.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture.dart';
import 'package:brick_scan/features/long_picture/presentation/long_picture_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final l10n = AppLocalizationsEn();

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

class _Opener extends StatelessWidget {
  const new(this.document);

  final ScanDocument document;

  @override
  Widget build(BuildContext context) => BrickScaffold(
    body: BrickButton(
      label: 'open',
      onPressed: () => LongPictureSheet.show(context, document),
    ),
  );
}

Future<(MemoryLongPictureRepository, _Target)> _open(
  WidgetTester tester, {
  int pages = 3,
  bool stressed = false,
}) async {
  final documents = MemoryDocumentRepository();
  final made = await documents.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: [for (var i = 0; i < pages; i++) '/p$i.jpg'],
  );
  final document = (made as Ok<ScanDocument, Object>).value;
  final pictures = MemoryLongPictureRepository()..pages = pages;
  final target = _Target();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentRepositoryProvider.overrideWithValue(documents),
        longPictureRepositoryProvider.overrideWithValue(pictures),
        exportTargetProvider.overrideWithValue(target),
      ],
      child: MaterialApp(
        theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: stressed
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child ?? const SizedBox(),
                ),
              )
            : null,
        home: _Opener(document),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (pictures, target);
}

Future<void> _share(WidgetTester tester) async {
  final share = find.bySemanticsLabel(l10n.longPictureShare);
  await tester.ensureVisible(share);
  await tester.pumpAndSettle();
  await tester.tap(share);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('sharing hands one picture of every page to the share sheet '
      'and clears the folder it was made in', (tester) async {
    final (pictures, target) = await _open(tester);
    await _share(tester);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(target.shared, ['/tmp/out/Lease.jpg']);
    expect(target.released, ['/tmp/out']);
    expect(pictures.asked.single.pageIds, isNull);
    expect(pictures.asked.single.gap, isTrue);
    expect(find.text(l10n.longPictureTitle), findsNothing);
  });

  testWidgets('a picture over the height limit says so, shares nothing and '
      'the smaller width then goes through', (tester) async {
    final (pictures, target) = await _open(tester, pages: 12);
    await _share(tester);
    await tester.pumpAndSettle();
    expect(find.text(l10n.longPictureTooTall), findsOneWidget);
    expect(target.shared, isEmpty);
    expect(target.released, ['/tmp/out']);
    await tester.tap(find.text(l10n.longPictureWidthNarrow));
    await tester.pumpAndSettle();
    expect(find.text(l10n.longPictureTooTall), findsNothing);
    await _share(tester);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(pictures.asked.last.width, LongPictureWidth.narrow);
    expect(target.shared, hasLength(1));
  });

  testWidgets('leaving pages out makes the picture from the rest', (
    tester,
  ) async {
    final (pictures, _) = await _open(tester);
    await tester.tap(find.text(l10n.longPicturePages(3, 3)));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.exportPageCheck(2)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.exportDone));
    await tester.pumpAndSettle();
    expect(find.text(l10n.longPicturePages(2, 3)), findsOneWidget);
    await _share(tester);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(pictures.asked.single.pageIds, hasLength(2));
  });

  testWidgets('the sheet fits at text scale 2.0, right to left, dark', (
    tester,
  ) async {
    await _open(tester, stressed: true);
    expect(find.bySemanticsLabel(l10n.longPictureShare), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
