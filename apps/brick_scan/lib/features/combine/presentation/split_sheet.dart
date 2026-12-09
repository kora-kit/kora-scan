import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

abstract final class SplitSheet {
  static Future<void> show(
    BuildContext context,
    ScanDocument document, {
    List<int> pageNumbers = const [],
  }) => context.push<void>(
    AppRoutes.splitLocation(document.id, pageNumbers: pageNumbers),
  );
}
