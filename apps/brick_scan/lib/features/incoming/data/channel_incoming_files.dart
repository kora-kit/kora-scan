import 'dart:async';
import 'dart:io';

import 'package:brick_scan/features/incoming/domain/incoming_files.dart';
import 'package:flutter/services.dart';

class ChannelIncomingFiles implements IncomingFiles {
  new() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == _arrived) await _drain();
    });
  }

  static const _channel = MethodChannel('dev.brick.brick_scan/incoming');
  static const _arrived = 'arrived';
  static const Map<String, IncomingRefusal> _refusals = {
    'unsupported': IncomingRefusal.unsupported,
    'too_large': IncomingRefusal.tooLarge,
    'too_many': IncomingRefusal.tooMany,
  };

  final _arrivals = StreamController<IncomingBatch>.broadcast();

  @override
  Future<IncomingBatch?> initial() => _take();

  @override
  Stream<IncomingBatch> get batches => _arrivals.stream;

  @override
  Future<void> discard(IncomingBatch batch) async {
    try {
      await _channel.invokeMethod<void>('discard', batch.id);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<void> _drain() async {
    while (true) {
      final batch = await _take();
      if (batch == null) return;
      _arrivals.add(batch);
    }
  }

  Future<IncomingBatch?> _take() async {
    try {
      final taken = await _channel.invokeMapMethod<String, Object?>('take');
      final id = taken?['id'];
      final items = taken?['items'];
      if (id is! String || items is! List<Object?>) return null;
      return IncomingBatch(
        id: id,
        items: [for (final item in items) await _item(item)],
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<IncomingItem> _item(Object? item) async {
    const unreadable = IncomingRefused(IncomingRefusal.unreadable);
    if (item is! Map<Object?, Object?>) return unreadable;
    final refused = item['refused'];
    if (refused != null) {
      return IncomingRefused(_refusals[refused] ?? IncomingRefusal.unreadable);
    }
    final path = item['path'];
    final name = item['name'];
    if (path is! String || name is! String) return unreadable;
    try {
      final kept = FileSystemEntity.typeSync(path, followLinks: false);
      if (kept != FileSystemEntityType.file) return unreadable;
      final file = File(path);
      final head = await file
          .openRead(0, incomingHeadLength)
          .expand((chunk) => chunk)
          .toList();
      return inspectIncoming(
        path: path,
        name: name,
        length: await file.length(),
        head: head,
      );
    } on FileSystemException {
      return unreadable;
    }
  }
}
