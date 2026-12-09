import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/feedback/domain/feedback_failure.dart';
import 'package:brick_scan/features/feedback/domain/feedback_outbox.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

typedef SystemShare = Future<ShareOutcome> Function({
  required String subject,
  required String text,
  required List<String> paths,
});

Future<ShareOutcome> shareThroughSystem({
  required String subject,
  required String text,
  required List<String> paths,
}) async {
  final result = await SharePlus.instance.share(
    ShareParams(
      text: text,
      subject: subject,
      files: paths.isEmpty
          ? null
          : [for (final path in paths) XFile(path, mimeType: 'image/png')],
    ),
  );
  return result.status == ShareResultStatus.success
      ? ShareOutcome.sent
      : ShareOutcome.dismissed;
}

class DeviceFeedbackOutbox implements FeedbackOutbox {
  const new(this._target, {this.systemShare = shareThroughSystem});

  final ExportTarget _target;
  final SystemShare systemShare;

  @override
  Future<Result<ShareOutcome, FeedbackFailure>> share({
    required String subject,
    required String text,
    required List<Uint8List> pictures,
  }) async {
    String? folder;
    try {
      final paths = <String>[];
      if (pictures.isNotEmpty) {
        final reserved = folder = await _target.reserveFolder();
        for (final (index, bytes) in pictures.indexed) {
          final path =
              '$reserved${Platform.pathSeparator}feedback-${index + 1}.png';
          await File(path).writeAsBytes(bytes, flush: true);
          paths.add(path);
        }
      }
      return Ok(await systemShare(subject: subject, text: text, paths: paths));
    } on FileSystemException {
      return const Err(FeedbackNotShared());
    } on PlatformException {
      return const Err(FeedbackNotShared());
    } finally {
      if (folder != null) await _release(folder);
    }
  }

  Future<void> _release(String folder) async {
    try {
      await _target.release(folder);
    } on FileSystemException {
      return;
    }
  }

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<bool> openPage(Uri page) async {
    if (!page.isScheme('https')) return false;
    try {
      return await launchUrl(page, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
