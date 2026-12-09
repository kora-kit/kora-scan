import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/editing/presentation/save_scan.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/library/presentation/library_banners.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

extension SaveScanText on AppLocalizations {
  String saveFormatName(SaveFormat format, CardLayout? layout) =>
      switch (format) {
        SaveFormat.pictures => saveScanFormatPictures,
        SaveFormat.pdf when layout == CardLayout.sidePerPage =>
          saveScanFormatPdfSides,
        SaveFormat.pdf => saveScanFormatPdf,
      };

  String cardLayoutName(CardLayout layout) => switch (layout) {
    CardLayout.oneSheet => saveScanLayoutSheet,
    CardLayout.sidePerPage => saveScanLayoutSides,
  };
}

PageSize regionPaper(BuildContext context) => switch (ExportPaper.defaultFor(
  Localizations.localeOf(context).countryCode,
)) {
  ExportPaper.letter => PageSize.letter,
  _ => PageSize.a4,
};

class SaveFolderChip extends ConsumerWidget {
  const new({required this.documentIds, required this.documents, super.key});

  final String documentIds;
  final List<ScanDocument> documents;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final target = await pickDocumentFolder(
      context,
      documents,
      title: l10n.saveScanFolderTitle,
    );
    if (target == null) return;
    final failure = await ref
        .read(saveScanProvider(documentIds).notifier)
        .moveTo(target.id);
    if (failure != null && context.mounted) {
      BrickToast.show(
        context,
        message: l10n.libraryFailure(failure),
        tone: BrickTone.danger,
        live: true,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final folder = ref
        .watch(folderTreeProvider)
        .byId(documents.firstOrNull?.folderId);
    return BrickIconButton(
      icon: Icons.folder_outlined,
      label: l10n.saveScanFolderChip(folder?.name ?? l10n.libraryNoFolder),
      onPressed: () => _choose(context, ref),
    );
  }
}

enum _Format { pdf, pdfSides, pictures }

class SaveFormatChip extends ConsumerWidget {
  const new({required this.documentIds, this.detail, super.key});

  final String documentIds;
  final DocumentDetail? detail;

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    CardLayout? layout,
  ) async {
    final l10n = AppLocalizations.of(context);
    final paper = regionPaper(context);
    final detail = this.detail;
    final choice = await BrickActionSheet.show<_Format>(
      context: context,
      title: l10n.saveScanFormatTitle,
      cancelLabel: l10n.libraryCancel,
      actions: [
        BrickSheetAction(
          value: _Format.pdf,
          label: l10n.saveScanFormatPdf,
          icon: Icons.picture_as_pdf_outlined,
        ),
        if (layout != null)
          BrickSheetAction(
            value: _Format.pdfSides,
            label: l10n.saveScanFormatPdfSides,
            icon: Icons.auto_stories_outlined,
          ),
        BrickSheetAction(
          value: _Format.pictures,
          label: l10n.saveScanFormatPictures,
          icon: Icons.image_outlined,
        ),
      ],
    );
    if (choice == null) return;
    final save = ref.read(saveScanProvider(documentIds).notifier)
      ..chooseFormat(
        choice == _Format.pictures ? SaveFormat.pictures : SaveFormat.pdf,
      );
    final wanted = switch (choice) {
      _Format.pdf => CardLayout.oneSheet,
      _Format.pdfSides => CardLayout.sidePerPage,
      _Format.pictures => layout,
    };
    if (detail == null || layout == null || wanted == layout) return;
    final failure = await save.setCardLayout(
      detail.document.id,
      wanted ?? layout,
      paper: paper,
    );
    if (failure != null && context.mounted) {
      BrickToast.show(
        context,
        message: l10n.saveScanLayoutFailed,
        tone: BrickTone.danger,
        live: true,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = ref.watch(
      saveScanProvider(documentIds).select((save) => save.format),
    );
    final layout = switch (detail) {
      final detail? => cardLayoutOf(detail.pages),
      null => null,
    };
    return BrickIconButton(
      icon: Icons.save_alt_rounded,
      label: l10n.saveScanFormatChip(l10n.saveFormatName(format, layout)),
      onPressed: () => _choose(context, ref, layout),
    );
  }
}

class CardLayoutChip extends ConsumerWidget {
  const new({required this.documentIds, required this.detail, super.key});

  final String documentIds;
  final DocumentDetail detail;

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    CardLayout current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final paper = regionPaper(context);
    final choice = await BrickActionSheet.show<CardLayout>(
      context: context,
      title: l10n.saveScanLayoutTitle,
      cancelLabel: l10n.libraryCancel,
      actions: [
        BrickSheetAction(
          value: CardLayout.oneSheet,
          label: l10n.saveScanLayoutSheet,
          icon: Icons.crop_portrait_rounded,
        ),
        BrickSheetAction(
          value: CardLayout.sidePerPage,
          label: l10n.saveScanLayoutSides,
          icon: Icons.auto_stories_outlined,
        ),
      ],
    );
    if (choice == null || choice == current) return;
    final failure = await ref
        .read(saveScanProvider(documentIds).notifier)
        .setCardLayout(detail.document.id, choice, paper: paper);
    if (failure != null && context.mounted) {
      BrickToast.show(
        context,
        message: l10n.saveScanLayoutFailed,
        tone: BrickTone.danger,
        live: true,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final layout = cardLayoutOf(detail.pages);
    if (layout == null) return const SizedBox.shrink();
    return BrickIconButton(
      icon: Icons.badge_outlined,
      label: l10n.saveScanLayoutChip(l10n.cardLayoutName(layout)),
      onPressed: () => _choose(context, ref, layout),
    );
  }
}
