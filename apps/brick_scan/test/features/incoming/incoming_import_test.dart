import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/incoming_gate.dart';
import 'package:brick_scan/app/incoming_import.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/data/memory_capture_repository.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/incoming/data/incoming_providers.dart';
import 'package:brick_scan/features/incoming/data/memory_incoming_files.dart';
import 'package:brick_scan/features/incoming/domain/incoming_failure.dart';
import 'package:brick_scan/features/incoming/domain/incoming_files.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/data/memory_library_preferences.dart';
import 'package:brick_scan/features/lock/data/lock_providers.dart';
import 'package:brick_scan/features/lock/data/memory_lock.dart';
import 'package:brick_scan/features/lock/domain/app_lock.dart';
import 'package:brick_scan/features/lock/presentation/lock_controller.dart';
import 'package:brick_scan/features/pdf_import/data/memory_pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/data/pdf_import_providers.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/vault/data/memory_vault_repository.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

IncomingFile _picture(String name) =>
    IncomingFile(path: '/in/$name', name: name, kind: IncomingKind.picture);

IncomingFile _pdf(String name) =>
    IncomingFile(path: '/in/$name', name: name, kind: IncomingKind.pdf);

class _World {
  new({
    bool lockOn = false,
    IncomingBatch? waiting,
    Set<String> unreadable = const {},
    Map<String, PdfImportFailure> pdfRefusals = const {},
    VaultFailure? vaultFailure,
  }) : incoming = MemoryIncomingFiles(waiting: waiting),
       documents = MemoryDocumentRepository(unreadablePaths: unreadable),
       pdfs = MemoryPdfImportRepository(refusals: pdfRefusals),
       vault = MemoryVaultRepository(loadFailure: vaultFailure),
       lockStore = MemoryLockStore((on: lockOn, delay: LockDelay.atOnce));

  final MemoryIncomingFiles incoming;
  final MemoryDocumentRepository documents;
  final MemoryPdfImportRepository pdfs;
  final MemoryVaultRepository vault;
  final MemoryLockStore lockStore;
  final captures = MemoryCaptureRepository();

  late final List<Override> overrides = [
    incomingFilesProvider.overrideWithValue(incoming),
    documentRepositoryProvider.overrideWithValue(documents),
    pdfImportRepositoryProvider.overrideWithValue(pdfs),
    vaultRepositoryProvider.overrideWithValue(vault),
    captureRepositoryProvider.overrideWithValue(captures),
    lockStoreProvider.overrideWithValue(lockStore),
    deviceAuthProvider.overrideWithValue(MemoryDeviceAuth()),
    screenShieldProvider.overrideWithValue(MemoryScreenShield()),
    libraryPreferencesProvider.overrideWithValue(
      MemoryLibraryPreferences(autoRead: false),
    ),
    clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 9, 10)),
  ];

  Future<ProviderContainer> start() async {
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    await container.read(lockControllerProvider.notifier).load();
    container
        .read(incomingImportProvider.notifier)
        .start(titleFor: _title, untitledPdf: _l10n.pdfImportUntitled);
    return container;
  }

  Future<List<ScanDocument>> rootDocuments() async {
    final listed = await documents.listDocuments(null);
    return (listed as Ok<List<ScanDocument>, DocumentFailure>).value;
  }
}

String _title(DateTime at, int pages) => 'Scan of $pages';

Future<IncomingResult?> _settled(ProviderContainer container) async {
  await pumpEventQueue();
  final importer = container.read(incomingImportProvider.notifier);
  await importer.settled;
  return importer.result;
}

void main() {
  test('pictures sent together become one document in the root', () async {
    final world = _World();
    final container = await world.start();
    world.incoming.arrive(
      IncomingBatch(
        id: 'b1',
        items: [_picture('a.jpg'), _picture('b.png'), _picture('c.jpg')],
      ),
    );

    final result = await _settled(container);

    final made = await world.rootDocuments();
    expect(made, hasLength(1));
    expect(made.single.pageCount, 3);
    expect(result?.pictureDocumentId, made.single.id);
    expect(result?.failure, isNull);
  });

  test('a PDF becomes its own document named after the file', () async {
    final world = _World();
    final container = await world.start();
    world.incoming.arrive(IncomingBatch(id: 'b1', items: [_pdf('Lease.pdf')]));

    final result = await _settled(container);

    expect(world.pdfs.imported, [
      (path: '/in/Lease.pdf', folderId: null, title: 'Lease'),
    ]);
    expect(result?.pdfDocumentIds, hasLength(1));
    expect(result?.pictureDocumentId, isNull);
  });

  for (final refusal in [
    IncomingRefusal.unsupported,
    IncomingRefusal.tooLarge,
  ]) {
    test(
      'a batch with a file refused as ${refusal.name} adds nothing',
      () async {
        final world = _World();
        final container = await world.start();
        world.incoming.arrive(
          IncomingBatch(
            id: 'b1',
            items: [_picture('a.jpg'), IncomingRefused(refusal)],
          ),
        );

        final result = await _settled(container);

        expect(await world.rootDocuments(), isEmpty);
        expect(world.pdfs.imported, isEmpty);
        expect(
          result?.failure,
          isA<IncomingNotAccepted>().having(
            (f) => f.refusal,
            'refusal',
            refusal,
          ),
        );
      },
    );
  }

  test('more pictures than a document holds are refused whole', () async {
    final world = _World();
    final container = await world.start();
    world.incoming.arrive(
      IncomingBatch(
        id: 'b1',
        items: [
          for (var i = 0; i <= maxIncomingPictures; i++) _picture('$i.jpg'),
        ],
      ),
    );

    final result = await _settled(container);

    expect(await world.rootDocuments(), isEmpty);
    expect(
      result?.failure,
      isA<IncomingNotAccepted>().having(
        (f) => f.refusal,
        'refusal',
        IncomingRefusal.tooMany,
      ),
    );
  });

  test('a picture the engine cannot read is reported, not added', () async {
    final world = _World(unreadable: {'/in/bad.jpg'});
    final container = await world.start();
    world.incoming.arrive(
      IncomingBatch(id: 'b1', items: [_picture('bad.jpg')]),
    );

    final result = await _settled(container);

    expect(await world.rootDocuments(), isEmpty);
    expect(
      result?.failure,
      isA<IncomingPicturesFailed>().having(
        (f) => f.failure,
        'failure',
        isA<DocumentImageUnreadable>(),
      ),
    );
  });

  test('a PDF the engine refuses is reported with its reason', () async {
    final world = _World(pdfRefusals: {'/in/x.pdf': const PdfProtected()});
    final container = await world.start();
    world.incoming.arrive(IncomingBatch(id: 'b1', items: [_pdf('x.pdf')]));

    final result = await _settled(container);

    expect(result?.documentIds, isEmpty);
    expect(
      result?.failure,
      isA<IncomingPdfFailed>().having(
        (f) => f.failure,
        'failure',
        isA<PdfProtected>(),
      ),
    );
  });

  test('a vault that cannot open adds nothing and says why', () async {
    final world = _World(vaultFailure: const VaultNewerData());
    final container = await world.start();
    world.incoming.arrive(IncomingBatch(id: 'b1', items: [_picture('a.jpg')]));

    final result = await _settled(container);

    expect(await world.rootDocuments(), isEmpty);
    expect(result?.failure, isA<IncomingVaultFailed>());
  });

  test('a batch waiting at launch is imported', () async {
    final world = _World(
      waiting: IncomingBatch(id: 'cold', items: [_picture('a.jpg')]),
    );
    final container = await world.start();

    final result = await _settled(container);

    expect(await world.rootDocuments(), hasLength(1));
    expect(result?.pictureDocumentId, isNotNull);
    expect(world.incoming.discarded, ['cold']);
  });

  test('a batch that arrives while locked waits for the unlock', () async {
    final world = _World(lockOn: true);
    final container = await world.start();
    world.incoming.arrive(IncomingBatch(id: 'b1', items: [_picture('a.jpg')]));
    await pumpEventQueue();

    expect(await world.rootDocuments(), isEmpty);
    expect(world.incoming.discarded, isEmpty);

    await container.read(lockControllerProvider.notifier).unlock('reason');
    final result = await _settled(container);

    expect(await world.rootDocuments(), hasLength(1));
    expect(result?.pictureDocumentId, isNotNull);
    expect(world.incoming.discarded, ['b1']);
  });

  test('temporary files are given back after success and failure', () async {
    final world = _World(unreadable: {'/in/bad.jpg'});
    final container = await world.start();
    world.incoming
      ..arrive(IncomingBatch(id: 'good', items: [_picture('a.jpg')]))
      ..arrive(IncomingBatch(id: 'bad', items: [_picture('bad.jpg')]))
      ..arrive(
        const IncomingBatch(
          id: 'refused',
          items: [IncomingRefused(IncomingRefusal.unsupported)],
        ),
      );

    await _settled(container);

    expect(world.incoming.discarded, ['good', 'bad', 'refused']);
  });

  group('on screen', () {
    Widget marker(String text) => BrickScaffold(body: Text(text));

    Future<GoRouter> pump(WidgetTester tester, _World world) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: AppRoutes.vault,
            builder: (context, state) => marker('library'),
          ),
          GoRoute(
            path: AppRoutes.capture,
            builder: (context, state) => marker('camera'),
          ),
          GoRoute(
            path: AppRoutes.review,
            builder: (context, state) => marker(
              'review-${state.pathParameters[AppRoutes.documentIdParameter]}',
            ),
          ),
          GoRoute(
            path: AppRoutes.saveScans,
            builder: (context, state) => marker(
              'save-${state.uri.queryParameters[AppRoutes.idsParameter]}',
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...world.overrides,
            appRouterProvider.overrideWithValue(router),
          ],
          child: MaterialApp.router(
            theme: BrickTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
            builder: (context, child) => IncomingGate(child: child!),
          ),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(IncomingGate)),
      );
      await container.read(lockControllerProvider.notifier).load();
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('pictures open their review on top of a scan in progress', (
      tester,
    ) async {
      final world = _World();
      await world.captures.store('/camera/1.jpg', folderId: null);
      final router = await pump(tester, world);
      router.push(AppRoutes.captureLocation(null)).ignore();
      await tester.pumpAndSettle();

      world.incoming.arrive(
        IncomingBatch(id: 'b1', items: [_picture('a.jpg')]),
      );
      await tester.pumpAndSettle();

      final made = (await world.rootDocuments()).single;
      expect(find.text('review-${made.id}'), findsOneWidget);
      expect(world.captures.held, hasLength(1));

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('camera'), findsOneWidget);
    });

    testWidgets('a PDF opens the save step', (tester) async {
      final world = _World();
      await pump(tester, world);

      world.incoming.arrive(
        IncomingBatch(id: 'b1', items: [_pdf('Lease.pdf')]),
      );
      await tester.pumpAndSettle();

      expect(find.text('save-pdf1'), findsOneWidget);
    });

    testWidgets('a refused file shows why and stays where the user was', (
      tester,
    ) async {
      final world = _World();
      await pump(tester, world);

      world.incoming.arrive(
        const IncomingBatch(
          id: 'b1',
          items: [IncomingRefused(IncomingRefusal.tooLarge)],
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(_l10n.incomingTooLarge), findsOneWidget);
      expect(find.text('library'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });
  });
}
