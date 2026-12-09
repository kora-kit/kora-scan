import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/export/presentation/export_pages_sheet.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture.dart';
import 'package:brick_scan/features/long_picture/presentation/long_picture_controller.dart';
import 'package:brick_scan/features/photo_save/presentation/photo_permission.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LongPictureSheet extends ConsumerWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).longPictureTitle,
        closeLabel: AppLocalizations.of(context).libraryCancel,
        builder: (_) => LongPictureSheet(document: document),
      );

  Future<void> _choosePages(BuildContext context, WidgetRef ref) async {
    final provider = longPictureControllerProvider(document.id);
    final pages = switch (ref.read(documentControllerProvider(document.id))) {
      AsyncData(value: Ok(:final value)) => value.pages,
      _ => null,
    };
    if (pages == null) return;
    final chosen = await ExportPagesSheet.show(
      context,
      pages: pages,
      chosen: ref.read(provider).pageIds,
    );
    if (chosen != null) ref.read(provider.notifier).setPages(chosen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final provider = longPictureControllerProvider(document.id);
    final controller = ref.read(provider.notifier);
    ref
      ..watch(documentControllerProvider(document.id))
      ..listen(provider, (previous, next) {
        final message = switch (next.phase) {
          LongPicturePhase.shared => l10n.exportShared,
          LongPicturePhase.saved => l10n.pagesToPhotosSaved(1),
          _ => null,
        };
        if (message == null) return;
        BrickToast.show(
          context,
          message: message,
          tone: BrickTone.success,
          live: true,
        );
        Navigator.of(context).pop();
      });
    final picture = ref.watch(provider);
    final failure = picture.failure;
    if (picture.phase == LongPicturePhase.making) {
      return BrickProgress(
        label: l10n.longPictureMaking,
        spinner: true,
        cancelLabel: l10n.libraryCancel,
        onCancel: controller.cancel,
      );
    }
    final count = picture.pageIds?.length ?? document.pageCount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          BrickStatusBanner(
            message: switch (failure) {
              LongPictureTooTall() => l10n.longPictureTooTall,
              LongPictureCancelled() => l10n.exportFailureCancelled,
              LongPictureBusy() => l10n.longPictureBusy,
              LongPictureDocumentMissing() => l10n.exportFailureMissing,
              LongPicturePageUnreadable() => l10n.printPageUnreadable,
              LongPictureNotWritten() => l10n.longPictureNotWritten,
              LongPicturePhotosDenied() => l10n.photoSaveDenied,
              LongPictureNotSaved() => l10n.photoSaveNotSaved,
              LongPictureUnexpected(:final code) =>
                l10n.exportFailureUnexpected(code),
            },
            tone: BrickTone.danger,
            icon: Icons.error_outline_rounded,
          ),
          SizedBox(height: spacing.md),
        ],
        if (document.pageCount > 1)
          BrickListItem(
            title: l10n.longPicturePages(count, document.pageCount),
            icon: Icons.filter_none_rounded,
            onTap: () => _choosePages(context, ref),
          ),
        BrickSwitchItem(
          title: l10n.longPictureGap,
          icon: Icons.horizontal_rule_rounded,
          value: picture.gap,
          onChanged: (on) => controller.setGap(on: on),
        ),
        SizedBox(height: spacing.sm),
        Semantics(
          label: l10n.longPictureWidth,
          container: true,
          child: BrickSegmentedChoice<LongPictureWidth>(
            segments: [
              BrickSegment(
                value: LongPictureWidth.standard,
                label: l10n.longPictureWidthStandard,
              ),
              BrickSegment(
                value: LongPictureWidth.narrow,
                label: l10n.longPictureWidthNarrow,
              ),
            ],
            selected: picture.width,
            onChanged: controller.setWidth,
          ),
        ),
        SizedBox(height: spacing.md),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          children: [
            BrickRoundButton(
              icon: Icons.ios_share_rounded,
              label: l10n.longPictureShare,
              tone: BrickRoundTone.accent,
              large: true,
              onPressed: () => controller.share(document.title),
            ),
            BrickRoundButton(
              icon: Icons.add_photo_alternate_outlined,
              label: l10n.photoSaveAction,
              large: true,
              onPressed: () async {
                if (!await agreeToSaveToPhotos(context, ref)) return;
                await controller.saveToPhotos(document.title);
              },
            ),
          ],
        ),
      ],
    );
  }
}
