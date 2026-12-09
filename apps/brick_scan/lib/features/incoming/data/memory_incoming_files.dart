import 'dart:async';

import 'package:brick_scan/features/incoming/domain/incoming_files.dart';

class MemoryIncomingFiles implements IncomingFiles {
  new({this.waiting});

  IncomingBatch? waiting;
  final discarded = <String>[];
  final _arrivals = StreamController<IncomingBatch>.broadcast();

  void arrive(IncomingBatch batch) => _arrivals.add(batch);

  @override
  Future<IncomingBatch?> initial() async {
    final batch = waiting;
    waiting = null;
    return batch;
  }

  @override
  Stream<IncomingBatch> get batches => _arrivals.stream;

  @override
  Future<void> discard(IncomingBatch batch) async => discarded.add(batch.id);
}
