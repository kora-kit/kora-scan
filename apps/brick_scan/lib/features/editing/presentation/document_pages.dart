import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

List<ScanPage> documentPages(WidgetRef ref, String documentId) =>
    switch (ref.read(documentControllerProvider(documentId)).value) {
      Ok(:final value) => value.pages,
      _ => const [],
    };

List<String> pageOrder(WidgetRef ref, String documentId) => [
  for (final page in documentPages(ref, documentId)) page.id,
];
