import 'dart:io';
import 'dart:ui' as ui;

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/feedback/data/device_feedback_outbox.dart';
import 'package:brick_scan/features/feedback/data/ui_picture_workshop.dart';
import 'package:brick_scan/features/feedback/domain/feedback_channels.dart';
import 'package:brick_scan/features/feedback/domain/feedback_failure.dart';
import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Folders implements ExportTarget {
  new(this.root);

  final Directory root;
  final released = <String>[];

  @override
  Future<String> reserveFolder() async => root.createTempSync('out').path;

  @override
  Future<void> release(String folder) async {
    released.add(folder);
    Directory(folder).deleteSync(recursive: true);
  }

  @override
  Future<ShareOutcome> share(
    List<String> paths, {
    required String mimeType,
  }) async => ShareOutcome.dismissed;

  @override
  Future<SaveOutcome> save(
    List<String> paths, {
    required String mimeType,
  }) async => const SaveDismissed();

  @override
  Future<Uint8List> read(String path) async => Uint8List(0);
}

Future<Uint8List> _plainPng(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFFFFFFF),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('feedback-test'));
  tearDown(() => root.deleteSync(recursive: true));

  testWidgets('a large picture is bounded and marking it changes the file', (
    tester,
  ) async {
    await tester.runAsync(() async {
      const workshop = UiPictureWorkshop();
      final file = File('${root.path}/wide.png')
        ..writeAsBytesSync(await _plainPng(2400, 1200));
      final opened = await workshop.open(file.path);
      expect(opened, isNotNull);
      expect((opened!.width, opened.height), (maxPictureSide, 800));
      final picture = FeedbackPicture(
        id: 'p',
        bytes: opened.bytes,
        width: opened.width,
        height: opened.height,
      );
      expect(await workshop.burn(picture), opened.bytes);
      final marked = await workshop.burn(
        picture.withMarks(const [
          PictureMark(
            shape: MarkShape.box,
            ink: MarkInk.red,
            argb: 0xFFFF0000,
            points: [(x: 0.2, y: 0.2), (x: 0.6, y: 0.7)],
          ),
        ]),
      );
      expect(marked, isNotNull);
      expect(marked, isNot(opened.bytes));
      final again = await workshop.open(
        (File('${root.path}/marked.png')..writeAsBytesSync(marked!)).path,
      );
      expect((again!.width, again.height), (maxPictureSide, 800));
    });
  });

  testWidgets('a file that is not a picture is refused', (tester) async {
    await tester.runAsync(() async {
      final file = File('${root.path}/notes.png')
        ..writeAsStringSync('not a picture');
      expect(await const UiPictureWorkshop().open(file.path), isNull);
      expect(
        await const UiPictureWorkshop().open('${root.path}/gone.png'),
        isNull,
      );
    });
  });

  test('sharing hands over the text and picture files, then cleans', () async {
    final folders = _Folders(root);
    String? sharedText;
    final sharedBytes = <List<int>>[];
    final outbox = DeviceFeedbackOutbox(
      folders,
      systemShare: ({required subject, required text, required paths}) async {
        sharedText = '$subject|$text';
        for (final path in paths) {
          sharedBytes.add(File(path).readAsBytesSync());
        }
        return ShareOutcome.sent;
      },
    );
    final result = await outbox.share(
      subject: 'Subject',
      text: 'Body',
      pictures: [
        Uint8List.fromList([1, 2, 3]),
        Uint8List.fromList([4, 5]),
      ],
    );
    expect(result, isA<Ok<ShareOutcome, FeedbackFailure>>());
    expect(sharedText, 'Subject|Body');
    expect(sharedBytes, [
      [1, 2, 3],
      [4, 5],
    ]);
    expect(folders.released, hasLength(1));
    expect(root.listSync(), isEmpty);
  });

  test(
    'a share sheet that fails is a typed failure and still cleans',
    () async {
      final folders = _Folders(root);
      final outbox = DeviceFeedbackOutbox(
        folders,
        systemShare: ({required subject, required text, required paths}) =>
            throw PlatformException(code: 'unavailable'),
      );
      final result = await outbox.share(
        subject: 'Subject',
        text: 'Body',
        pictures: [
          Uint8List.fromList([1]),
        ],
      );
      expect(
        result,
        isA<Err<ShareOutcome, FeedbackFailure>>().having(
          (err) => err.failure,
          'failure',
          isA<FeedbackNotShared>(),
        ),
      );
      expect(root.listSync(), isEmpty);
    },
  );

  test('the issue link carries only the kind and a title', () {
    const channels = FeedbackChannels(
      repositoryUrl: 'https://code.example/brick/scan/',
    );
    final page = channels.issuePage(label: 'problem', title: 'Problem: Sign');
    expect(page!.origin, 'https://code.example');
    expect(page.path, '/brick/scan/issues/new');
    expect(page.queryParameters, {
      'title': 'Problem: Sign',
      'labels': 'problem',
    });
  });

  test('no project page and no contact address are set', () {
    const channels = FeedbackChannels();
    expect(channels.takesIssues, isFalse);
    expect(channels.issuePage(label: 'idea', title: 'Idea'), isNull);
    expect(channels.contactAddress, isEmpty);
    expect(
      const FeedbackChannels(repositoryUrl: 'http://plain.example/x')
          .takesIssues,
      isFalse,
    );
  });
}
