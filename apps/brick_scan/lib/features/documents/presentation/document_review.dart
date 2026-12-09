import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/presentation/page_tools_menu.dart';
import 'package:brick_scan/features/editing/presentation/review_pages.dart';
import 'package:brick_scan/features/text/presentation/text_status_strip.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DocumentReview extends ConsumerStatefulWidget {
  const new({required this.detail, super.key});

  final DocumentDetail detail;

  @override
  ConsumerState<DocumentReview> createState() => _DocumentReviewState();
}

class _DocumentReviewState extends ConsumerState<DocumentReview> {
  int _index = 0;

  ScanPage get _page {
    final pages = widget.detail.pages;
    return pages[_index.clamp(0, pages.length - 1)];
  }

  Future<void> _open(ScanPage page) async {
    setState(() => _index = widget.detail.pages.indexOf(page));
    await PageToolsMenu.show(
      context,
      ref,
      documentId: widget.detail.document.id,
      page: page,
      pageCount: widget.detail.pages.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final detail = widget.detail;
    final page = _page;
    final controller = ref.read(
      documentControllerProvider(detail.document.id).notifier,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextStatusStrip(documentId: detail.document.id),
        Expanded(
          child: ReviewPaper(page: page, onTap: () => _open(page)),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.spacing.xs),
          child: Text(
            l10n
                .reviewMeta(
                  l10n.reviewPageOf(page.position + 1, detail.pages.length),
                  l10n.reviewPixels(page.width, page.height),
                  l10n.pageLook(page.look),
                )
                .toUpperCase(),
            textAlign: TextAlign.center,
            style: tokens.typography.mono.copyWith(color: tokens.colors.muted),
          ),
        ),
        ReviewStrip(pages: detail.pages, selected: page, onOpen: _open),
        _ReviewTools(
          page: page,
          onLook: page.fromPdf
              ? null
              : (look) => controller.setLook(page.id, look),
          onSign: () => context.push(AppRoutes.signPath(detail.document.id)),
          onEdit: () => _open(page),
        ),
      ],
    );
  }
}

class _ReviewTools extends StatelessWidget {
  const new({
    required this.page,
    required this.onLook,
    required this.onSign,
    required this.onEdit,
  });

  final ScanPage page;
  final ValueChanged<PageLook>? onLook;
  final VoidCallback onSign;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surfaceRaised,
        border: Border(top: BorderSide(color: tokens.colors.outline)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrickPillBar<PageLook>(
              padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
              pills: [
                for (final look in PageLook.values)
                  BrickPill(value: look, label: l10n.pageLook(look)),
              ],
              selected: page.look,
              onChanged: onLook,
            ),
            SizedBox(height: tokens.spacing.sm),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: BrickButton(
                      label: l10n.signMenu,
                      icon: Icons.draw_outlined,
                      variant: BrickButtonVariant.tonal,
                      onPressed: onSign,
                    ),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  Expanded(
                    child: BrickButton(
                      label: l10n.reviewEditPage,
                      icon: Icons.tune_rounded,
                      variant: BrickButtonVariant.tonal,
                      onPressed: onEdit,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
