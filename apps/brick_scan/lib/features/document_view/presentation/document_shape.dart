import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:brick_scan/features/document_view/domain/page_columns.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/document_view/presentation/document_reading.dart';
import 'package:brick_scan/features/document_view/presentation/document_tool_links.dart';
import 'package:brick_scan/features/document_view/presentation/view_settings.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_shape.g.dart';

@riverpod
DocumentShape? documentShape(Ref ref, String documentId) {
  final pages = switch (ref.watch(documentControllerProvider(documentId))) {
    AsyncData(value: Ok(:final value)) => value.pages.length,
    _ => null,
  };
  if (pages == null) return null;
  final text = switch (ref.watch(documentReadingProvider(documentId))) {
    AsyncData(value: Ok(:final value)) => anyText(value),
    _ => false,
  };
  return (
    pageCount: pages,
    columns: ref.watch(pageColumnsProvider).value ?? defaultPageColumns,
    anyText: text,
    pending: pendingTools,
  );
}
