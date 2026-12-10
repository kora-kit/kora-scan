import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:material_ui/material_ui.dart';

abstract final class MergeSheet {
  static Future<void> show(BuildContext context, ScanDocument document) =>
      showMany(context, [document.id]);

  static Future<void> showMany(BuildContext context, List<String> ids) =>
      context.push<void>(AppRoutes.mergeLocation(ids));
}
