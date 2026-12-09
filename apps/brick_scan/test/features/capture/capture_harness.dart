import 'dart:async';

import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/data/memory_capture_repository.dart';
import 'package:brick_scan/features/capture/data/preferences_capture_mode_store.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../documents/harness.dart';

final firstShot = DateTime.utc(2026, 12, 9, 14, 30);

class FakeCamera implements PageCamera {
  new({this.opening = CameraOpening.ready, this.hasCamera = true});

  CameraOpening opening;
  bool hasCamera;
  bool failNext = false;
  int opened = 0;
  int closed = 0;
  int _shots = 0;
  final forgotten = <String>[];
  final List<String> paths = [];

  @override
  Future<bool> available() async => hasCamera;

  @override
  Future<CameraOpening> open() async {
    opened++;
    return opening;
  }

  final frameSink = StreamController<PreviewFrame>.broadcast();

  @override
  Widget preview({Widget? overlay}) =>
      Stack(children: [const SizedBox.expand(), ?overlay]);

  @override
  Stream<PreviewFrame> frames() => frameSink.stream;

  @override
  Future<CameraShot> takePicture() async {
    if (failNext) {
      failNext = false;
      return const ShotFailed();
    }
    final path = '/tmp/shot-${_shots++}.jpg';
    paths.add(path);
    return ShotTaken(path);
  }

  @override
  Future<void> forget(String path) async => forgotten.add(path);

  @override
  Future<void> close() async => closed++;
}

class FakeIntroStore implements CameraIntroStore {
  new({this.explained = false});

  bool explained;

  @override
  Future<bool> wasExplained() async => explained;

  @override
  Future<void> markExplained() async => explained = true;
}

class CaptureWorld {
  final camera = FakeCamera();
  final intro = FakeIntroStore(explained: true);
  final modes = MemoryCaptureModeStore();
  final auto = MemoryAutoCaptureStore(on: false);
  MemoryCaptureRepository captures = MemoryCaptureRepository(
    clock: () => firstShot,
  );
  final documents = MemoryDocumentRepository();
  final source = FakeImageSource();

  List<Override> get overrides => [
    pageCameraProvider.overrideWithValue(camera),
    cameraIntroStoreProvider.overrideWithValue(intro),
    captureModeStoreProvider.overrideWithValue(modes),
    autoCaptureStoreProvider.overrideWithValue(auto),
    captureRepositoryProvider.overrideWithValue(captures),
    documentRepositoryProvider.overrideWithValue(documents),
    pageImageSourceProvider.overrideWithValue(source),
  ];
}

Future<void> pumpCapture(
  WidgetTester tester,
  CaptureWorld world, {
  bool stressed = false,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.vault,
    routes: [
      GoRoute(
        path: AppRoutes.vault,
        builder: (context, state) => const BrickScaffold(body: SizedBox()),
      ),
      GoRoute(
        path: AppRoutes.capture,
        builder: (context, state) => CaptureScreen(
          folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
        ),
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) => BrickScaffold(
          title: state.pathParameters[AppRoutes.documentIdParameter],
          body: const SizedBox(),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: world.overrides,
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
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(router.push<void>(AppRoutes.captureLocation(null)));
  await tester.pumpAndSettle();
}

Future<void> shoot(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(control(l10n.captureShutter));
    await tester.pumpAndSettle();
  }
}

Finder control(String label) =>
    find.bySemanticsLabel(RegExp('^${RegExp.escape(label)}'));
