import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_picture_converter.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/sign/data/memory_screen_posture.dart';
import 'package:brick_scan/features/sign/data/memory_sign_repository.dart';
import 'package:brick_scan/features/sign/data/sign_providers.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/presentation/sign_canvas.dart';
import 'package:brick_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:brick_scan/features/sign/presentation/sign_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../documents/harness.dart';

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
  required MemorySignRepository sign,
  bool stressed = false,
  bool onSecondPage = false,
  bool stamp = false,
  FakeImageSource? images,
}) async {
  final documents = MemoryDocumentRepository();
  final lease = await _lease(documents);
  final opened = await documents.getDocument(lease.id);
  final second = (opened as Ok<DocumentDetail, Object>).value.pages[1].id;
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
        builder: (_, _) => SignScreen(
          documentId: lease.id,
          startPage: onSecondPage ? second : null,
          stamp: stamp,
        ),
      ),
      ...signatureRoutes,
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        signRepositoryProvider.overrideWithValue(sign),
        screenPostureProvider.overrideWithValue(MemoryScreenPosture()),
        pageImageSourceProvider.overrideWithValue(images ?? FakeImageSource()),
        pictureConverterProvider.overrideWithValue(MemoryPictureConverter()),
        documentRepositoryProvider.overrideWithValue(documents),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 9)),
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
  testWidgets('a drawn signature is saved, placed and signed into a copy', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    await _open(tester, sign: sign);
    expect(find.text(_l10n.signDrawnNotice), findsOneWidget);
    expect(find.text(_l10n.signSave), findsOneWidget);
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signatureDraw));
    await tester.pumpAndSettle();
    await _draw(tester);
    await tester.tap(find.text(_l10n.signaturePadKeep));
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

  testWidgets('a signature from a photo is kept and placed like a drawn one', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    final images = FakeImageSource()
      ..picks.add(const ImagesChosen(['/in/signature.jpg']));
    await _open(tester, sign: sign, images: images);
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signatureFromPhoto));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signaturePhotoChoose));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signaturePhotoSave));
    await tester.pumpAndSettle();
    expect(sign.imported.single.path, '/in/signature.jpg');
    expect(find.bySemanticsLabel(_l10n.signPlacementLabel), findsOneWidget);
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    expect(
      sign.placed.single.placements.single.signatureId,
      sign.signatures.single.id,
    );
    expect(sign.placed.single.drawing, isNull);
  });

  testWidgets('a refused signing is explained and the placements stay', (
    tester,
  ) async {
    final sign = MemorySignRepository(failure: const SignOutOfBounds());
    await sign.save([
      [(x: 1, y: 1, pressure: 0.5)],
    ]);
    await _open(tester, sign: sign);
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
    final pages = await _open(tester, sign: sign);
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
    await _open(tester, sign: sign, stressed: true);
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BrickMediaTile));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_l10n.signRemove), findsOneWidget);
  });

  testWidgets('a drawing used once is placed and not kept', (tester) async {
    final sign = MemorySignRepository();
    await _open(tester, sign: sign);
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signatureDraw));
    await tester.pumpAndSettle();
    await _draw(tester);
    await tester.ensureVisible(find.text(_l10n.signaturePadOnce));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signaturePadOnce));
    await tester.pumpAndSettle();
    expect(sign.signatures, isEmpty);
    expect(find.bySemanticsLabel(_l10n.signPlacementLabel), findsOneWidget);
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    final placed = sign.placed.single;
    expect(placed.placements.single.signatureId, isNull);
    expect(placed.drawing?.single.length, greaterThan(1));
  });

  testWidgets('typed text is placed on the page and sent as text', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    final pages = await _open(tester, sign: sign);
    await tester.tap(find.text(_l10n.stampAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(BrickInput), ' Paid in full ');
    await tester.tap(find.text(_l10n.stampPlace));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_l10n.signPlacementLabel), findsOneWidget);
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    final sent = sign.placed.single;
    expect(sent.drawing, isNull);
    final placed = sent.placements.single;
    expect(placed.text, 'Paid in full');
    expect(placed.signatureId, isNull);
    expect(placed.pageId, pages.first);
    expect(placed.left + placed.width, lessThanOrEqualTo(1));
  });

  testWidgets('opened for a page with a stamp, the stamp lands there', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    final pages = await _open(
      tester,
      sign: sign,
      onSecondPage: true,
      stamp: true,
    );
    await tester.enterText(find.byType(BrickInput), 'Received');
    await tester.tap(find.text(_l10n.stampPlace));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    final placed = sign.placed.single.placements.single;
    expect(placed.text, 'Received');
    expect(placed.pageId, pages[1]);
  });

  testWidgets(
    'a stamp copied to the other page lands on both, undo takes it back',
    (tester) async {
      final sign = MemorySignRepository();
      final pages = await _open(tester, sign: sign);
      await tester.tap(find.text(_l10n.stampAdd));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(BrickInput), 'Paid');
      await tester.tap(find.text(_l10n.stampPlace));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.exportCopyToPages));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.exportDone));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(_l10n.exportUndo));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(_l10n.signPlacementLabel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.exportCopyToPages));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.exportDone));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.signSave));
      await tester.pumpAndSettle();
      final placed = sign.placed.single.placements;
      expect(placed.map((p) => p.pageId), pages);
      expect(placed.map((p) => p.text), ['Paid', 'Paid']);
    },
  );

  testWidgets('a placed stamp can be turned and is sent turned', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    await _open(tester, sign: sign);
    await tester.tap(find.text(_l10n.stampAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(BrickInput), 'Paid');
    await tester.tap(find.text(_l10n.stampPlace));
    await tester.pumpAndSettle();
    final box = tester.getSemantics(
      find.bySemanticsLabel(_l10n.signPlacementLabel),
    );
    final owner = tester
        .renderObject(find.bySemanticsLabel(_l10n.signPlacementLabel))
        .owner!
        .semanticsOwner!;
    final actions = [
      for (final id in box.getSemanticsData().customSemanticsActionIds!)
        (id, CustomSemanticsAction.getAction(id)!.label),
    ];
    final right = actions.firstWhere((a) => a.$2 == _l10n.exportTurnRight).$1;
    owner
      ..performAction(box.id, SemanticsAction.customAction, right)
      ..performAction(box.id, SemanticsAction.customAction, right);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_l10n.signPlacementLabel), findsOneWidget);
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    expect(sign.placed.single.placements.single.turn, 30);
  });

  testWidgets("today's date is offered in the reader's own format", (
    tester,
  ) async {
    final sign = MemorySignRepository();
    await _open(tester, sign: sign);
    await tester.tap(find.text(_l10n.stampAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.stampToday));
    await tester.pump();
    await tester.tap(find.text(_l10n.stampPlace));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    expect(sign.placed.single.placements.single.text, '12/9/2026');
  });

  testWidgets('text that cannot be used stays in the sheet with a reason', (
    tester,
  ) async {
    final sign = MemorySignRepository()
      ..stampFailure = const SignTextUnsupported();
    await _open(tester, sign: sign);
    await tester.tap(find.text(_l10n.stampAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.stampPlace));
    await tester.pumpAndSettle();
    expect(
      find.text(_l10n.signFailure(const SignTextTooLong())),
      findsOneWidget,
    );
    await tester.enterText(find.byType(BrickInput), '承認');
    await tester.tap(find.text(_l10n.stampPlace));
    await tester.pumpAndSettle();
    expect(
      find.text(_l10n.signFailure(const SignTextUnsupported())),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(_l10n.signPlacementLabel), findsNothing);
  });

  testWidgets('text and a drawing used once are saved together', (
    tester,
  ) async {
    final sign = MemorySignRepository();
    await _open(tester, sign: sign);
    await tester.tap(find.text(_l10n.stampAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(BrickInput), 'Approved');
    await tester.tap(find.text(_l10n.stampPlace));
    await tester.pumpAndSettle();
    final page = tester.getRect(
      find
          .descendant(of: find.byType(SignCanvas), matching: find.byType(Image))
          .first,
    );
    await tester.tapAt(page.topLeft + const Offset(4, 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signatureDraw));
    await tester.pumpAndSettle();
    await _draw(tester);
    await tester.ensureVisible(find.text(_l10n.signaturePadOnce));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signaturePadOnce));
    await tester.pumpAndSettle();
    await tester.tapAt(page.topLeft + const Offset(4, 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.signSave));
    await tester.pumpAndSettle();
    final sent = sign.placed.single;
    expect(sent.drawing, isNotNull);
    expect(
      [for (final placed in sent.placements) placed.text],
      ['Approved', null],
    );
  });
}
