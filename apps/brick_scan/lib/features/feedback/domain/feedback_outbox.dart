import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/feedback/domain/feedback_failure.dart';

abstract interface class FeedbackOutbox {
  Future<Result<ShareOutcome, FeedbackFailure>> share({
    required String subject,
    required String text,
    required List<Uint8List> pictures,
  });

  Future<void> copy(String text);

  Future<bool> openPage(Uri page);
}
