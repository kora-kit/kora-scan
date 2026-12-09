import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/page_straightening.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_flight_picture.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

const _step = Duration(milliseconds: 20);

final Finder _flight = find.byType(CaptureFlightPicture);

Finder get _picture =>
    find.descendant(of: _flight, matching: find.byType(FittedBox));

Future<void> _untilFlying(WidgetTester tester) async {
  for (var i = 0; i < 10 && _picture.evaluate().isEmpty; i++) {
    await tester.pump(_step);
  }
}

Future<List<Rect>> _path(WidgetTester tester) async {
  final rects = <Rect>[];
  for (var i = 0; i < 100 && _flight.evaluate().isNotEmpty; i++) {
    if (_picture.evaluate().isNotEmpty) rects.add(tester.getRect(_picture));
    await tester.pump(_step);
  }
  return rects;
}

Finder _tray(int pages) => find.bySemanticsLabel(
  RegExp('^${RegExp.escape(l10n.captureTrayPages(pages))}'),
);

void main() {
  testWidgets('a taken picture flies from the stage to the tray and the '
      'count rises when it lands', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    final stage = tester.getRect(find.byKey(FakeCamera.previewKey));
    await tester.tap(control(l10n.captureShutter));
    await _untilFlying(tester);
    expect(_flight, findsOneWidget);
    expect(_tray(1), findsNothing);
    final path = await _path(tester);
    expect(path.first.overlaps(stage), isTrue);
    expect(path.first.width, greaterThan(stage.width / 2));
    expect(_flight, findsNothing);
    final tray = tester.getRect(_tray(1));
    expect(tray.contains(path.last.center), isTrue);
    expect(path.last.width, lessThan(path.first.width / 2));
    for (final (index, rect) in path.indexed.skip(1)) {
      expect(rect.width, lessThanOrEqualTo(path[index - 1].width));
    }
    expect(_tray(1), findsOneWidget);
  });

  testWidgets('the tray keeps the earlier count until the next picture '
      'lands', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await tester.tap(control(l10n.captureShutter));
    await _untilFlying(tester);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(_tray(2), findsOneWidget);
  });

  testWidgets('a found page flies from where it was, a picture with no '
      'outline flies whole', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    final stage = tester.getRect(find.byKey(FakeCamera.previewKey));
    await tester.tap(control(l10n.captureShutter));
    await _untilFlying(tester);
    final whole = (await _path(tester)).first;
    world.captures.found = const PageCorners(
      topLeft: Offset(150, 200),
      topRight: Offset(450, 200),
      bottomRight: Offset(450, 600),
      bottomLeft: Offset(150, 600),
    );
    await tester.tap(control(l10n.captureShutter));
    await _untilFlying(tester);
    final page = (await _path(tester)).first;
    expect(page.width, lessThan(whole.width * 0.75));
    expect((page.center - stage.center).distance, lessThan(stage.width / 4));
  });

  testWidgets('the next picture can be taken and the stage touched while '
      'one is flying', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureShutter));
    await _untilFlying(tester);
    expect(_flight, findsOneWidget);
    await tester.tapAt(tester.getCenter(_picture));
    await tester.pump(_step);
    expect(world.camera.focused, hasLength(1));
    await tester.tap(control(l10n.captureShutter));
    await tester.pump(_step);
    expect(world.camera.paths, hasLength(2));
    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
    expect(_tray(2), findsOneWidget);
  });

  testWidgets('with reduced motion the picture fades into the tray without '
      'travelling', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world, reducedMotion: true);
    await tester.tap(control(l10n.captureShutter));
    await _untilFlying(tester);
    expect(find.byType(ShutterFlash), findsNothing);
    final path = await _path(tester);
    expect(path, isNotEmpty);
    expect(path.toSet(), hasLength(1));
    expect(world.captures.held, hasLength(1));
    expect(tester.getRect(_tray(1)).contains(path.first.center), isTrue);
  });

  testWidgets('closing the camera while a picture is flying leaves nothing '
      'behind', (tester) async {
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      session: SessionMode.perCapture,
    );
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureShutter));
    await _untilFlying(tester);
    expect(_flight, findsOneWidget);
    await tester.tap(control(l10n.captureClose));
    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('straightening carries each corner of the outline to a corner of the '
      'box', () {
    const box = Size(300, 400);
    const outline = PageCorners(
      topLeft: Offset(0.2, 0.1),
      topRight: Offset(0.9, 0.2),
      bottomRight: Offset(0.8, 0.95),
      bottomLeft: Offset(0.1, 0.8),
    );
    final matrix = straightening(outline, box)!;
    final corners = {
      outline.topLeft: Offset.zero,
      outline.topRight: const Offset(300, 0),
      outline.bottomRight: const Offset(300, 400),
      outline.bottomLeft: const Offset(0, 400),
    };
    for (final MapEntry(key: from, value: to) in corners.entries) {
      final moved = straightened(matrix, from.scale(box.width, box.height));
      expect((moved - to).distance, lessThan(1e-6));
    }
    const flat = PageCorners(
      topLeft: Offset(0.5, 0.5),
      topRight: Offset(0.6, 0.6),
      bottomRight: Offset(0.7, 0.7),
      bottomLeft: Offset(0.8, 0.8),
    );
    expect(straightening(flat, box), isNull);
  });
}
