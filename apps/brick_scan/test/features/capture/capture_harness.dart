import 'dart:async';
import 'dart:typed_data';

import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/data/memory_capture_repository.dart';
import 'package:brick_scan/features/capture/data/preferences_capture_settings_store.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:brick_scan/features/codes/data/code_providers.dart';
import 'package:brick_scan/features/codes/data/memory_code_actions.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../documents/harness.dart';

final firstShot = DateTime.utc(2026, 12, 9, 14, 30);

const saveStepMarker = 'save-step';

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

  static const Key previewKey = ValueKey<String>('fake-camera-preview');

  @override
  double? previewAspectRatio;

  @override
  Widget preview({Widget? overlay}) => Stack(
    key: previewKey,
    fit: StackFit.expand,
    children: [const SizedBox.expand(), ?overlay],
  );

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

  TorchAnswer torchAnswer = TorchAnswer.done;
  final torch = <bool>[];
  final focused = <(Offset, bool)>[];
  int freed = 0;
  ZoomRange range = const ZoomRange(min: 1, max: 4);
  final zooms = <double>[];

  @override
  Future<TorchAnswer> setTorch({required bool on}) async {
    torch.add(on);
    return torchAnswer;
  }

  @override
  Future<void> focusAt(Offset point, {required bool hold}) async =>
      focused.add((point, hold));

  @override
  Future<void> focusFreely() async => freed++;

  @override
  Future<ZoomRange> zoomRange() async => range;

  @override
  Future<void> setZoom(double level) async => zooms.add(level);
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
  DateTime now = firstShot;
  final camera = FakeCamera();
  final intro = FakeIntroStore(explained: true);
  final settings = MemoryCaptureSettingsStore(
    const CaptureSettings(autoCapture: false, introduced: true),
  );
  MemoryCaptureRepository captures = MemoryCaptureRepository(
    clock: () => firstShot,
  );
  final documents = MemoryDocumentRepository();
  final source = FakeImageSource();
  final codeActions = MemoryCodeActions();

  List<Override> get overrides => [
    pageCameraProvider.overrideWithValue(camera),
    captureClockProvider.overrideWithValue(() => now),
    cameraIntroStoreProvider.overrideWithValue(intro),
    captureSettingsStoreProvider.overrideWithValue(settings),
    captureRepositoryProvider.overrideWithValue(captures),
    documentRepositoryProvider.overrideWithValue(documents),
    pageImageSourceProvider.overrideWithValue(source),
    codeActionsProvider.overrideWithValue(codeActions),
  ];
}

Future<void> pumpCapture(
  WidgetTester tester,
  CaptureWorld world, {
  bool stressed = false,
  bool reducedMotion = false,
  String? documentId,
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
          documentId:
              state.uri.queryParameters[AppRoutes.captureDocumentParameter],
        ),
      ),
      ...captureDetailRoutes,
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) => BrickScaffold(
          title: state.pathParameters[AppRoutes.documentIdParameter],
          body: const SizedBox(),
        ),
      ),
      GoRoute(
        path: AppRoutes.review,
        builder: (context, state) => BrickScaffold(
          title: state.pathParameters[AppRoutes.documentIdParameter],
          body: state.uri.queryParameters.containsKey(AppRoutes.freshParameter)
              ? const Text(saveStepMarker)
              : const SizedBox(),
        ),
      ),
      GoRoute(
        path: AppRoutes.saveScans,
        builder: (context, state) => BrickScaffold(
          title: state.uri.queryParameters[AppRoutes.idsParameter],
          body: const Text(saveStepMarker),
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
            : reducedMotion
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              )
            : null,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(
    router.push<void>(AppRoutes.captureLocation(null, documentId: documentId)),
  );
  await tester.pumpAndSettle();
}

final _previewFrame = PreviewFrame(
  luma: Uint8List(16),
  width: 4,
  height: 4,
  rowStride: 4,
);

final emptyTableFrame = PreviewFrame(
  luma: Uint8List.fromList([
    for (var cell = 0; cell < 256; cell++)
      if ((cell ~/ 64 + cell % 16 ~/ 4).isEven) 40 else 220,
  ]),
  width: 16,
  height: 16,
  rowStride: 16,
);

const framePeriod = Duration(milliseconds: 100);

Future<void> watch(
  WidgetTester tester,
  CaptureWorld world,
  PageCorners? outline,
  Duration time, {
  PreviewFrame? frame,
}) async {
  world.captures.outline = outline;
  for (var passed = framePeriod; passed <= time; passed += framePeriod) {
    world.now = world.now.add(framePeriod);
    world.camera.frameSink.add(frame ?? _previewFrame);
    await tester.pump();
    await tester.pump();
  }
}

Future<void> shoot(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(control(l10n.captureShutter));
    await tester.pumpAndSettle();
  }
}

Future<void> openPages(WidgetTester tester, String label) async {
  await tester.tap(find.bySemanticsLabel(RegExp('^${RegExp.escape(label)}')));
  await tester.pumpAndSettle();
}

Future<void> openTray(WidgetTester tester, String label) async {
  await openPages(tester, label);
  await tester.tap(control(l10n.capturePagesAll));
  await tester.pumpAndSettle();
}

Future<void> showPage(WidgetTester tester, int item) async {
  if (find.text(l10n.captureTrayTitle).evaluate().isEmpty) {
    await tester.tap(control(l10n.capturePagesAll));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.bySemanticsLabel(l10n.captureTrayItem(item)).last);
  await tester.pumpAndSettle();
}

Future<void> trayAction(WidgetTester tester, int item, String action) async {
  await showPage(tester, item);
  await tester.tap(control(action));
  await tester.pumpAndSettle();
}

Future<void> closePages(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Finder control(String label) =>
    find.bySemanticsLabel(RegExp('^${RegExp.escape(label)}(\n|\$)'));
