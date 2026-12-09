import 'package:brick_scan/features/document_view/domain/text_outlet.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class SystemTextOutlet implements TextOutlet {
  const new();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }
}

class MemoryTextOutlet implements TextOutlet {
  final copied = <String>[];
  final shared = <String>[];

  @override
  Future<void> copy(String text) async => copied.add(text);

  @override
  Future<void> share(String text) async => shared.add(text);
}
