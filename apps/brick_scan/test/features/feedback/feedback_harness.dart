import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/feedback/data/feedback_providers.dart';
import 'package:brick_scan/features/feedback/data/memory_feedback_outbox.dart';
import 'package:brick_scan/features/feedback/data/memory_picture_workshop.dart';
import 'package:brick_scan/features/feedback/data/system_device_source.dart';
import 'package:brick_scan/features/feedback/domain/feedback_channels.dart';
import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final feedbackL10n = AppLocalizationsEn();
const settingsStub = 'settings stand-in';

class FakePictures implements PageImageSource {
  new([this.paths = const []]);

  List<String> paths;
  int discarded = 0;

  @override
  Future<PickedImages> pickImages() async =>
      paths.isEmpty ? const ImagesNotChosen() : ImagesChosen(paths);

  @override
  Future<void> discardPicked() async => discarded++;
}

class FeedbackFakes {
  final outbox = MemoryFeedbackOutbox();
  final workshop = MemoryPictureWorkshop();
  final pictures = FakePictures();
}

Future<FeedbackFakes> pumpFeedback(
  WidgetTester tester, {
  FeedbackChannels? channels,
  bool stressed = false,
}) async {
  final fakes = FeedbackFakes();
  final router = GoRouter(
    initialLocation: AppRoutes.settings,
    routes: [
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) =>
            const BrickScaffold(body: Text(settingsStub)),
      ),
      ...feedbackRoutes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        feedbackOutboxProvider.overrideWithValue(fakes.outbox),
        pictureWorkshopProvider.overrideWithValue(fakes.workshop),
        pageImageSourceProvider.overrideWithValue(fakes.pictures),
        deviceSourceProvider.overrideWithValue(const MemoryDeviceSource()),
        if (channels != null)
          feedbackChannelsProvider.overrideWithValue(channels),
      ],
      child: MaterialApp.router(
        routerConfig: router,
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
      ),
    ),
  );
  await tester.pumpAndSettle();
  router.push(AppRoutes.feedback).ignore();
  await tester.pumpAndSettle();
  return fakes;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> chooseArea(WidgetTester tester, FeedbackArea area) =>
    tapVisible(tester, find.text(feedbackL10n.feedbackAreaName(area)));

Future<void> describe(WidgetTester tester, String text) async {
  final field = find.byType(EditableText).first;
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> openPreview(WidgetTester tester) =>
    tapVisible(tester, find.text(feedbackL10n.feedbackCheck));

Future<void> settleToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

Future<void> sendFromPreview(WidgetTester tester) async {
  await tester.tap(find.text(feedbackL10n.feedbackSend));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}
