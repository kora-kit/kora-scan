import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/export/presentation/export_failure_text.dart';
import 'package:kora_scan/features/photo_save/presentation/pages_to_photos_controller.dart';
import 'package:kora_scan/features/photo_save/presentation/photo_permission.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class PagesToPhotosSheet extends ConsumerWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      KoraBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).pagesToPhotosTitle,
        closeLabel: AppLocalizations.of(context).libraryCancel,
        builder: (_) => PagesToPhotosSheet(document: document),
      );

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    if (!await agreeToSaveToPhotos(context, ref)) return;
    await ref
        .read(pagesToPhotosControllerProvider(document.id).notifier)
        .save(document.title);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final provider = pagesToPhotosControllerProvider(document.id);
    ref.listen(provider, (previous, next) {
      if (next.phase != PagesToPhotosPhase.saved) return;
      KoraToast.show(
        context,
        message: l10n.pagesToPhotosSaved(next.saved),
        tone: KoraTone.success,
        live: true,
      );
      Navigator.of(context).pop();
    });
    final saving = ref.watch(provider);
    final failure = saving.failure;
    if (saving.phase == PagesToPhotosPhase.working) {
      return KoraProgress(
        label: l10n.pagesToPhotosWorking,
        spinner: true,
        cancelLabel: l10n.libraryCancel,
        onCancel: ref.read(provider.notifier).cancel,
      );
    }
    final problem = switch (saving.phase) {
      PagesToPhotosPhase.denied => l10n.photoSaveDenied,
      PagesToPhotosPhase.notSaved => l10n.photoSaveNotSaved,
      _ => failure == null ? null : l10n.exportFailure(failure),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (problem != null) ...[
          KoraStatusBanner(
            message: problem,
            tone: KoraTone.danger,
            icon: Icons.error_outline_rounded,
          ),
          SizedBox(height: tokens.spacing.md),
        ],
        Text(
          l10n.pagesToPhotosMessage(l10n.libraryPages(document.pageCount)),
          style: tokens.typography.callout.copyWith(color: tokens.colors.muted),
        ),
        SizedBox(height: tokens.spacing.md),
        Center(
          child: KoraRoundButton(
            icon: Icons.add_photo_alternate_outlined,
            label: l10n.photoSaveAction,
            tone: KoraRoundTone.accent,
            large: true,
            onPressed: () => _save(context, ref),
          ),
        ),
      ],
    );
  }
}
