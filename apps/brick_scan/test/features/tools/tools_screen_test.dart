import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/data/preferences_capture_settings_store.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/session_look.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/data/memory_library_preferences.dart';
import 'package:brick_scan/features/library/data/memory_library_repository.dart';
import 'package:brick_scan/features/pdf_import/data/memory_pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/data/pdf_import_providers.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_repository.dart';
import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:brick_scan/features/tools/presentation/tool_text.dart';
import 'package:brick_scan/features/tools/presentation/tools_screen.dart';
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

final l10n = AppLocalizationsEn();

class _Pictures implements PageImageSource {
  final picks = <PickedImages>[];

  @override
  Future<PickedImages> pickImages() async =>
      picks.isEmpty ? const ImagesNotChosen() : picks.removeAt(0);

  @override
  Future<void> discardPicked() async {}
}

class ToolsWorld {
  final documents = MemoryDocumentRepository();
  final pdfs = MemoryPdfImportRepository(
    refusals: {'/in/party.txt': const TextFileCharacters()},
  );
  final textFiles = <PickedPdf>[];
  final pictures = _Pictures();
  final settings = MemoryCaptureSettingsStore(
    const CaptureSettings(guide: CaptureGuide.book),
  );

  Future<ScanDocument> add(String title, {int pages = 1}) async {
    final made = await documents.createFromImages(
      folderId: null,
      title: title,
      imagePaths: [for (var i = 0; i < pages; i++) '/$title-$i.jpg'],
    );
    return (made as Ok<ScanDocument, Object>).value;
  }
}

Widget _marker(String text) => BrickScaffold(body: Text(text));

Future<void> pumpTools(
  WidgetTester tester,
  ToolsWorld world, {
  bool stressed = false,
}) async {
  final trash = MemoryTrashRepository();
  final router = GoRouter(
    initialLocation: AppRoutes.tools,
    routes: [
      GoRoute(
        path: AppRoutes.tools,
        builder: (context, state) => const ToolsScreen(),
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) => _marker(
          'document-${state.pathParameters[AppRoutes.documentIdParameter]}',
        ),
      ),
      GoRoute(
        path: AppRoutes.review,
        builder: (context, state) => _marker('review-screen'),
      ),
      GoRoute(
        path: AppRoutes.capture,
        builder: (context, state) => _marker('capture-screen'),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => _marker('settings-screen'),
      ),
      GoRoute(
        path: AppRoutes.redact,
        builder: (context, state) => _marker(
          'redact-${state.pathParameters[AppRoutes.documentIdParameter]}',
        ),
      ),
      GoRoute(
        path: AppRoutes.split,
        builder: (context, state) => _marker(
          'split-${state.pathParameters[AppRoutes.documentIdParameter]}',
        ),
      ),
      GoRoute(
        path: AppRoutes.erase,
        builder: (context, state) =>
            _marker('erase-${state.pathParameters[AppRoutes.pageIdParameter]}'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        vaultRepositoryProvider.overrideWithValue(MemoryVaultRepository()),
        documentRepositoryProvider.overrideWithValue(world.documents),
        trashRepositoryProvider.overrideWithValue(trash),
        libraryRepositoryProvider.overrideWithValue(
          MemoryLibraryRepository(documents: world.documents, trash: trash),
        ),
        libraryPreferencesProvider.overrideWithValue(
          MemoryLibraryPreferences(),
        ),
        captureSettingsStoreProvider.overrideWithValue(world.settings),
        pdfImportRepositoryProvider.overrideWithValue(world.pdfs),
        pageImageSourceProvider.overrideWithValue(world.pictures),
        textFileSourceProvider.overrideWithValue(
          MemoryPdfFileSource(world.textFiles),
        ),
      ],
      child: MaterialApp.router(
        theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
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
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder tile(ScanTool tool, {bool recent = false}) =>
    find.byKey(ValueKey((tool, recent: recent)));

Future<void> fromDocuments(WidgetTester tester, ScanTool tool) async {
  await openTile(tester, tool);
  await tester.tap(find.text(l10n.toolsFromDocuments));
  await tester.pumpAndSettle();
}

Future<void> openTile(WidgetTester tester, ScanTool tool) async {
  await tester.ensureVisible(tile(tool));
  await tester.pumpAndSettle();
  await tester.tap(tile(tool));
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  GoRouter.of(tester.element(find.byType(BrickScaffold).last)).pop();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every tool has a tile under the heading of its group', (
    tester,
  ) async {
    await pumpTools(tester, ToolsWorld());
    for (final group in ToolGroup.values) {
      expect(find.text(l10n.toolGroupName(group)), findsOneWidget);
    }
    for (final tool in ScanTool.values) {
      expect(
        find.descendant(
          of: tile(tool),
          matching: find.text(l10n.toolName(tool)),
        ),
        findsOneWidget,
      );
    }
    for (final tool in ScanTool.values) {
      final own = tester.getTopLeft(find.text(l10n.toolGroupName(tool.group)));
      expect(tester.getTopLeft(tile(tool)).dy, greaterThan(own.dy));
      final next = tool.group.index + 1;
      if (next < ToolGroup.values.length) {
        final following = tester.getTopLeft(
          find.text(l10n.toolGroupName(ToolGroup.values[next])),
        );
        expect(tester.getTopLeft(tile(tool)).dy, lessThan(following.dy));
      }
    }
  });

  testWidgets('a tool that needs nothing opens its screen at once', (
    tester,
  ) async {
    final world = ToolsWorld();
    await pumpTools(tester, world);
    await openTile(tester, ScanTool.idCard);
    expect(find.text('capture-screen'), findsOneWidget);
    expect(world.settings.settings.guide, CaptureGuide.idCard);
  });

  testWidgets('the whiteboard tile opens the camera with the whiteboard look '
      'for that session only', (tester) async {
    final world = ToolsWorld();
    await pumpTools(tester, world);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ToolsScreen)),
    );
    await openTile(tester, ScanTool.whiteboard);
    expect(find.text('capture-screen'), findsOneWidget);
    expect(container.read(sessionLookProvider), PageLook.whiteboard);
    expect(world.settings.settings.guide, CaptureGuide.document);
    expect(world.settings.settings.look, PageLook.cleanColour);
    await goBack(tester);
    expect(container.read(sessionLookProvider), isNull);
  });

  testWidgets('a tool that needs a document asks for one, then opens', (
    tester,
  ) async {
    final world = ToolsWorld();
    final lease = await world.add('Lease');
    await pumpTools(tester, world);
    await openTile(tester, ScanTool.blackOut);
    expect(find.text(l10n.toolBlackOutAbout), findsOneWidget);
    expect(find.text(l10n.toolsFromPhotos), findsOneWidget);
    expect(find.text(l10n.toolsFromFiles), findsNothing);
    expect(find.text(l10n.toolsPickDocument), findsNothing);
    await tester.tap(find.text(l10n.toolsFromDocuments));
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsPickDocument), findsOneWidget);
    expect(find.text('redact-${lease.id}'), findsNothing);
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    expect(find.text('redact-${lease.id}'), findsOneWidget);
  });

  testWidgets('bringing pictures in opens the scan they made', (tester) async {
    final world = ToolsWorld()
      ..pictures.picks.add(const ImagesChosen(['/in/a.jpg', '/in/b.jpg']));
    await pumpTools(tester, world);
    await openTile(tester, ScanTool.importPictures);
    expect(find.text('review-screen'), findsOneWidget);
  });

  testWidgets('a tool given pictures from the phone opens on the scan they '
      'made without asking again', (tester) async {
    final world = ToolsWorld()
      ..pictures.picks.add(const ImagesChosen(['/in/a.jpg']));
    await world.add('Lease');
    await pumpTools(tester, world);
    await openTile(tester, ScanTool.blackOut);
    await tester.tap(find.text(l10n.toolsFromPhotos));
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsPickDocument), findsNothing);
    expect(find.textContaining('redact-'), findsOneWidget);
  });

  testWidgets('a document with one page cannot be chosen for taking out '
      'pages and says why', (tester) async {
    final world = ToolsWorld();
    await world.add('Receipt');
    final report = await world.add('Report', pages: 3);
    await pumpTools(tester, world);
    await fromDocuments(tester, ScanTool.takeOutPages);
    expect(find.text(l10n.toolsPickNeedsPages), findsOneWidget);
    await tester.tap(find.text('Receipt'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsPickDocument), findsOneWidget);
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('split-${report.id}'), findsOneWidget);
  });

  testWidgets('erasing asks which page when the document has several', (
    tester,
  ) async {
    final world = ToolsWorld();
    await world.add('Report', pages: 2);
    await pumpTools(tester, world);
    await fromDocuments(tester, ScanTool.erase);
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsPickPage), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.toolsPickPageLabel(2)));
    await tester.pumpAndSettle();
    expect(find.textContaining('erase-'), findsOneWidget);
  });

  testWidgets('with no documents the picker offers to scan, never an error', (
    tester,
  ) async {
    await pumpTools(tester, ToolsWorld());
    await fromDocuments(tester, ScanTool.sign);
    expect(find.text(l10n.libraryEmptyTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(BrickButton, l10n.libraryScan));
    await tester.pumpAndSettle();
    expect(find.text('capture-screen'), findsOneWidget);
  });

  testWidgets('searching by a keyword shows that tool and hides groups '
      'with no match', (tester) async {
    await pumpTools(tester, ToolsWorld());
    await tester.tap(find.bySemanticsLabel(l10n.toolsSearch));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Rédact');
    await tester.pumpAndSettle();
    expect(tile(ScanTool.blackOut), findsOneWidget);
    expect(tile(ScanTool.sign), findsNothing);
    expect(find.text(l10n.toolGroupName(ToolGroup.scan)), findsNothing);
    await tester.enterText(find.byType(EditableText), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsNoMatch), findsOneWidget);
  });

  testWidgets('the hub and its picker fit at text scale 2.0 right to left', (
    tester,
  ) async {
    final world = ToolsWorld();
    await world.add('A document with quite a long title to wrap', pages: 2);
    await pumpTools(tester, world, stressed: true);
    expect(tester.takeException(), isNull);
    expect(
      find.byType(BrickRoundButton),
      findsNWidgets(ScanTool.values.length + LaterTool.values.length),
    );
    final first = tester.getTopRight(tile(ScanTool.scanPages));
    final second = tester.getTopRight(tile(ScanTool.idCard));
    await fromDocuments(tester, ScanTool.reorderPages);
    expect(find.text(l10n.toolsPickDocument), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(first.dy != second.dy || second.dx < first.dx, isTrue);
  });

  testWidgets('search lists the tools opened lately before anything is typed, '
      'newest first', (tester) async {
    await pumpTools(tester, ToolsWorld());
    await tester.tap(find.bySemanticsLabel(l10n.toolsSearch));
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsRecent), findsNothing);
    await openTile(tester, ScanTool.lockApp);
    await goBack(tester);
    await openTile(tester, ScanTool.idCard);
    await goBack(tester);
    expect(find.text(l10n.toolsRecent), findsOneWidget);
    final newest = tester.getTopLeft(tile(ScanTool.idCard, recent: true));
    final older = tester.getTopLeft(tile(ScanTool.lockApp, recent: true));
    expect(newest.dy < older.dy || newest.dx < older.dx, isTrue);
    await tester.enterText(find.byType(EditableText), 'smaller');
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsRecent), findsNothing);
    expect(tile(ScanTool.makeSmaller), findsOneWidget);
  });

  testWidgets('a tool that works on files offers files as a source', (
    tester,
  ) async {
    await pumpTools(tester, ToolsWorld());
    await openTile(tester, ScanTool.password);
    expect(find.text(l10n.toolPasswordAbout), findsOneWidget);
    expect(find.text(l10n.toolsFromFiles), findsOneWidget);
  });

  testWidgets('a text tool says what it does, takes a file and opens the '
      'document it made', (tester) async {
    for (final tool in [ScanTool.textToPdf, ScanTool.markdownToPdf]) {
      final world = ToolsWorld()
        ..textFiles.add((path: '/in/notes.md', name: 'notes.md'));
      await pumpTools(tester, world);
      expect(tool.group, ToolGroup.convert);
      await openTile(tester, tool);
      expect(find.text(l10n.toolAbout(tool)!), findsOneWidget);
      expect(find.text(l10n.toolsFromDocuments), findsNothing);
      expect(find.text(l10n.toolsFromPhotos), findsNothing);
      expect(world.pdfs.imported, isEmpty);
      await tester.tap(find.text(l10n.toolsChooseFile));
      await tester.pumpAndSettle();
      expect(world.pdfs.imported.single.path, '/in/notes.md');
      expect(world.pdfs.imported.single.title, 'notes');
      expect(find.text('document-pdf1'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a text tool left without choosing brings nothing in, and a '
      'file it cannot set is explained', (tester) async {
    final world = ToolsWorld()
      ..textFiles.add((path: '/in/party.txt', name: 'party.txt'));
    await pumpTools(tester, world, stressed: true);
    await openTile(tester, ScanTool.textToPdf);
    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsChooseFile), findsNothing);
    expect(find.text(l10n.pdfImportSummaryTitle), findsNothing);
    await openTile(tester, ScanTool.textToPdf);
    await tester.tap(find.text(l10n.toolsChooseFile));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(world.pdfs.imported, isEmpty);
    expect(find.text(l10n.textImportCharacters), findsOneWidget);
  });

  testWidgets('tools that are not built sit in their own group, each tagged '
      'coming soon in words, after every working tool', (tester) async {
    await pumpTools(tester, ToolsWorld());
    final heading = tester.getTopLeft(find.text(l10n.toolsGroupLater));
    for (final tool in ScanTool.values) {
      expect(tester.getTopLeft(tile(tool)).dy, lessThan(heading.dy));
    }
    for (final tool in LaterTool.values) {
      final own = find.byKey(ValueKey(tool));
      expect(tester.getTopLeft(own).dy, greaterThan(heading.dy));
      expect(
        find.descendant(of: own, matching: find.text(l10n.toolsLaterBadge)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(l10n.toolsLaterLabel(l10n.laterToolName(tool))),
        findsOneWidget,
      );
    }
  });

  testWidgets('a coming soon tile opens no tool, only a note about the '
      'Brick PDF app', (tester) async {
    final world = ToolsWorld();
    await world.add('Lease');
    await pumpTools(tester, world);
    final own = find.byKey(const ValueKey(LaterTool.unlockPdf));
    await tester.ensureVisible(own);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: own, matching: find.byType(BrickRoundButton)),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsLaterMessage), findsOneWidget);
    expect(find.text(l10n.toolsFromDocuments), findsNothing);
    expect(find.text(l10n.toolsPickDocument), findsNothing);
    await tester.tap(find.text(l10n.toolsLaterClose));
    await tester.pumpAndSettle();
    expect(find.text(l10n.toolsLaterMessage), findsNothing);
    expect(find.text(l10n.toolsTitle), findsOneWidget);
    expect(
      LaterTool.values.map((tool) => tool.destination),
      everyElement(isNull),
    );
  });

  testWidgets('Word, OpenDocument, RTF and old Word files to PDF are coming '
      'soon tiles that open nothing', (tester) async {
    const tools = [
      (LaterTool.wordToPdf, 'docx'),
      (LaterTool.openDocumentToPdf, 'odt'),
      (LaterTool.rtfToPdf, 'rich text'),
      (LaterTool.oldWordToPdf, 'legacy'),
    ];
    final world = ToolsWorld()
      ..textFiles.add((path: '/in/letter.docx', name: 'letter.docx'));
    await pumpTools(tester, world);
    for (final (tool, _) in tools) {
      final own = find.byKey(ValueKey(tool));
      await tester.ensureVisible(own);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: own, matching: find.text(l10n.toolsLaterBadge)),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: own, matching: find.byType(BrickRoundButton)),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.toolsLaterMessage), findsOneWidget);
      expect(find.text(l10n.toolsChooseFile), findsNothing);
      await tester.tap(find.text(l10n.toolsLaterClose));
      await tester.pumpAndSettle();
    }
    expect(world.pdfs.imported, isEmpty);
    await tester.tap(find.bySemanticsLabel(l10n.toolsSearch));
    await tester.pumpAndSettle();
    for (final (tool, word) in tools) {
      await tester.enterText(find.byType(EditableText), word);
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(tool)), findsOneWidget, reason: word);
      expect(find.text(l10n.toolsLaterBadge), findsOneWidget, reason: word);
    }
  });

  testWidgets('search finds a coming soon tool by a keyword and still shows '
      'its badge', (tester) async {
    await pumpTools(tester, ToolsWorld());
    await tester.tap(find.bySemanticsLabel(l10n.toolsSearch));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'excel');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(LaterTool.pdfToSheets)), findsOneWidget);
    expect(find.byKey(const ValueKey(LaterTool.officeToPdf)), findsOneWidget);
    expect(find.byKey(const ValueKey(LaterTool.repairPdf)), findsNothing);
    expect(find.text(l10n.toolsLaterBadge), findsNWidgets(2));
    expect(find.text(l10n.toolsNoMatch), findsNothing);
  });
}
