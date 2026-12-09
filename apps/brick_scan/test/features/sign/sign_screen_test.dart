import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/sign/data/memory_sign_repository.dart';
import 'package:brick_scan/features/sign/data/sign_providers.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/presentation/sign_screen.dart';
import 'package:brick_scan/features/unlock/data/store_unavailable_unlock_store.dart';
import 'package:brick_scan/features/unlock/data/unlock_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

Future<ScanDocument> _lease(MemoryDocumentRepository documents) async {
  final created = await documents.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: ['/a.png', '/b.png'],
  );
  return (created as Ok<ScanDocument, Object>).value;
}

Future<List<String>> _open(
  WidgetTester tester, {
  required LifetimeUnlockStore store,
  required MemorySignRepository sign,
  bool stressed = false,
}) async {
  final documents = MemoryDocumentRepository();
  final lease = await _lease(documents);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => BrickScaffold(
          body: BrickButton(
            label: 'open',
            onPressed: () => context.push('/sign'),
          ),
        ),
      ),
      GoRoute(
        path: '/sign',
        builder: (_, _) => SignScreen(documentId: lease.id),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        lifetimeUnlockStoreProvider.overrideWithValue(store),
        signRepositoryProvider.overrideWithValue(sign),
        documentRepositoryProvider.overrideWithValue(documents),
      ],
      child: MaterialApp.router(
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
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  final detail = await documents.getDocument(lease.id);
  return [
    for (final page in (detail as Ok<DocumentDetail, Object>).value.pages)
      page.id,
  ];
}

Future<void> _draw(WidgetTester tester) async {
  final pad = find.bySemanticsLabel(_l10n.signaturePadLabel);
  final gesture = await tester.startGesture(tester.getCenter(pad));
  await gesture.moveBy(const Offset(40, 10));
  await gesture.moveBy(const Offset(40, -10));
  await gesture.up();
  await tester.pump();
}

void main() {
  testWidgets('signing while locked offers the unlock', (tester) async {
    await _open(
      tester,
      store: const StoreUnavailableUnlockStore(),
      sign: MemorySignRepository(),
    );
    expect(find.text(_l10n.unlockBuy), findsOneWidget);
    expect(find.text(_l10n.signAdd), findsNothing);
  });

  testWidgets('a drawn signature is saved, placed and signed into a copy', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    await _open(
      tester,
      store: MemoryLifetimeUnlockStore(unlocked: true),
      sign: sign,
    );
    expect(find.text(_l10n.signDrawnNotice), findsOneWidget);
    expect(find.text(_l10n.signSave), findsOneWidget);
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signatureDraw));
    await tester.pumpAndSettle();
    await _draw(tester);
    await tester.tap(find.text(_l10n.signaturePadSave));
    await tester.pumpAndSettle();
    expect(sign.saved.single.single.length, greaterThan(1));
    expect(find.bySemanticsLabel(_l10n.signPlacementLabel), findsOneWidget);
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    final placed = sign.placed.single.placements.single;
    expect(placed.signatureId, sign.signatures.single.id);
    expect(placed.left + placed.width, lessThanOrEqualTo(1));
    expect(find.text(_l10n.signTitle), findsNothing);
  });

  testWidgets('a refused signing is explained and the placements stay', (
    tester,
  ) async {
    final sign = MemorySignRepository(failure: const SignOutOfBounds());
    await sign.save([
      [(x: 1, y: 1, pressure: 0.5)],
    ]);
    await _open(
      tester,
      store: MemoryLifetimeUnlockStore(unlocked: true),
      sign: sign,
    );
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BrickMediaTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.signOutOfBounds), findsOneWidget);
    expect(find.bySemanticsLabel(_l10n.signPlacementLabel), findsOneWidget);
  });

  testWidgets('the second page can be signed instead of the first', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    await sign.save([
      [(x: 1, y: 1, pressure: 0.5)],
    ]);
    final pages = await _open(
      tester,
      store: MemoryLifetimeUnlockStore(unlocked: true),
      sign: sign,
    );
    await tester.tap(find.text(_l10n.signNextPage));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.signPageOf(2, 2)), findsOneWidget);
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BrickMediaTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    expect(sign.placed.single.placements.single.pageId, pages[1]);
  });

  testWidgets('the screen fits at double text size, right to left, dark', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    await sign.save([
      [(x: 1, y: 1, pressure: 0.5)],
    ]);
    await _open(
      tester,
      store: MemoryLifetimeUnlockStore(unlocked: true),
      sign: sign,
      stressed: true,
    );
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BrickMediaTile));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_l10n.signRemove), findsOneWidget);
  });
}
