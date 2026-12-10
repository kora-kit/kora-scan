import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/domain/scan_page.dart';
import 'package:kora_scan/features/documents/presentation/document_controller.dart';

List<ScanPage> documentPages(WidgetRef ref, String documentId) =>
    switch (ref.read(documentControllerProvider(documentId)).value) {
      Ok(:final value) => value.pages,
      _ => const [],
    };

List<String> pageOrder(WidgetRef ref, String documentId) => [
  for (final page in documentPages(ref, documentId)) page.id,
];
