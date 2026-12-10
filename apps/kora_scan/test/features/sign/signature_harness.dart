import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/capture/data/capture_providers.dart';
import 'package:kora_scan/features/documents/data/document_providers.dart';
import 'package:kora_scan/features/documents/data/memory_picture_converter.dart';
import 'package:kora_scan/features/sign/data/memory_screen_posture.dart';
import 'package:kora_scan/features/sign/data/memory_sign_repository.dart';
import 'package:kora_scan/features/sign/data/sign_providers.dart';
import 'package:kora_scan/features/sign/domain/saved_signature.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_scan/l10n/app_localizations_en.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../capture/capture_harness.dart';
import '../documents/harness.dart';

final l10n = AppLocalizationsEn();

class SignatureWorld {
  final sign = MemorySignRepository();
  final posture = MemoryScreenPosture();
  final camera = FakeCamera();
  final intro = FakeIntroStore(explained: true);
  final images = FakeImageSource();
  final pictures = MemoryPictureConverter();
  final results = <PickedSignature?>[];

  List<Override> get overrides => [
    signRepositoryProvider.overrideWithValue(sign),
    screenPostureProvider.overrideWithValue(posture),
    pageCameraProvider.overrideWithValue(camera),
    cameraIntroStoreProvider.overrideWithValue(intro),
    pageImageSourceProvider.overrideWithValue(images),
    pictureConverterProvider.overrideWithValue(pictures),
  ];

  Future<void> open(
    WidgetTester tester,
    String location, {
    bool stressed = false,
    Size? size,
  }) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => KoraScaffold(
            body: KoraButton(
              label: 'open',
              onPressed: () async =>
                  results.add(await context.push<PickedSignature>(location)),
            ),
          ),
        ),
        ...signatureRoutes,
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp.router(
          theme: stressed ? KoraTheme.dark() : KoraTheme.light(),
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
  }
}

Future<void> drawStroke(
  WidgetTester tester, {
  Offset from = Offset.zero,
}) async {
  final pad = find.bySemanticsLabel(l10n.signaturePadLabel);
  final gesture = await tester.startGesture(tester.getCenter(pad) + from);
  await gesture.moveBy(const Offset(40, 10));
  await gesture.moveBy(const Offset(40, -10));
  await gesture.up();
  await tester.pump();
}

bool enabled(WidgetTester tester, String label) =>
    tester
        .widget<KoraButton>(find.widgetWithText(KoraButton, label))
        .onPressed !=
    null;
