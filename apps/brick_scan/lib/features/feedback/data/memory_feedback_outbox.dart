import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/feedback/domain/feedback_failure.dart';
import 'package:brick_scan/features/feedback/domain/feedback_outbox.dart';

typedef SharedFeedback = ({
  String subject,
  String text,
  List<Uint8List> pictures,
});

class MemoryFeedbackOutbox implements FeedbackOutbox {
  new({
    this.outcome = ShareOutcome.sent,
    this.fails = false,
    this.opens = true,
  });

  ShareOutcome outcome;
  bool fails;
  bool opens;
  final shared = <SharedFeedback>[];
  final copied = <String>[];
  final pages = <Uri>[];

  @override
  Future<Result<ShareOutcome, FeedbackFailure>> share({
    required String subject,
    required String text,
    required List<Uint8List> pictures,
  }) async {
    if (fails) return const Err(FeedbackNotShared());
    shared.add((subject: subject, text: text, pictures: pictures));
    return Ok(outcome);
  }

  @override
  Future<void> copy(String text) async => copied.add(text);

  @override
  Future<bool> openPage(Uri page) async {
    pages.add(page);
    return opens;
  }
}
