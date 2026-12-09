import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/page_columns.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/document_view/presentation/document_reading.dart';
import 'package:brick_scan/features/document_view/presentation/document_status.dart';
import 'package:brick_scan/features/document_view/presentation/page_grid.dart';
import 'package:brick_scan/features/document_view/presentation/page_tool_links.dart';
import 'package:brick_scan/features/document_view/presentation/recognition_sheet.dart';
import 'package:brick_scan/features/document_view/presentation/view_settings.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentBody extends ConsumerWidget {
  const new({
    required this.detail,
    required this.onOpen,
    required this.onRename,
    super.key,
  });

  final DocumentDetail detail;
  final PageAction onOpen;
  final ValueChanged<String> onRename;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.brick.spacing;
    final document = detail.document;
    final readings = switch (ref.watch(documentReadingProvider(document.id))) {
      AsyncData(value: Ok(:final value)) => {
        for (final reading in value) reading.page.id: reading,
      },
      _ => const <String, PageReading>{},
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: RecognitionChip(
                  documentId: document.id,
                  onOpen: () => RecognitionSheet.show(context, document),
                ),
              ),
              SizedBox(height: spacing.xs),
              TitleSuggestions(document: document, onUse: onRename),
            ],
          ),
        ),
        Expanded(
          child: PageGrid(
            pages: detail.pages,
            states: readings,
            columns: ref.watch(pageColumnsProvider).value ?? defaultPageColumns,
            onOpen: onOpen,
            onTools: (page) => openPageTools(
              context,
              ref,
              documentId: document.id,
              page: page,
              pageCount: detail.pages.length,
            ),
            onPinch: (by) => ref.read(pageColumnsProvider.notifier).change(by),
          ),
        ),
      ],
    );
  }
}
