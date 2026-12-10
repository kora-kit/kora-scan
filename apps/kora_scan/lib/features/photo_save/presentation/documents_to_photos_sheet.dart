import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/export/presentation/export_failure_text.dart';
import 'package:kora_scan/features/photo_save/presentation/documents_to_photos_controller.dart';
import 'package:kora_scan/features/photo_save/presentation/photo_permission.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class DocumentsToPhotosSheet extends ConsumerWidget {
  const new({required this.documents, super.key});

  final List<ScanDocument> documents;

  static Future<void> show(
    BuildContext context,
    List<ScanDocument> documents,
  ) => KoraBottomSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context).pagesToPhotosTitle,
    closeLabel: AppLocalizations.of(context).libraryCancel,
    builder: (_) => DocumentsToPhotosSheet(documents: documents),
  );

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    if (!await agreeToSaveToPhotos(context, ref)) return;
    await ref.read(documentsToPhotosControllerProvider.notifier).save([
      for (final document in documents)
        (id: document.id, title: document.title),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final provider = documentsToPhotosControllerProvider;
    ref.listen(provider, (previous, next) {
      if (next.phase != DocumentsToPhotosPhase.saved) return;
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
    if (saving.phase == DocumentsToPhotosPhase.working) {
      return KoraProgress(
        label: l10n.pagesToPhotosWorking,
        detail: l10n.printManyStep(saving.index + 1, documents.length),
        spinner: true,
        cancelLabel: l10n.libraryCancel,
        onCancel: ref.read(provider.notifier).cancel,
      );
    }
    final problem = switch (saving.phase) {
      DocumentsToPhotosPhase.denied => l10n.photoSaveDenied,
      DocumentsToPhotosPhase.notSaved => l10n.photoSaveNotSaved,
      _ => failure == null ? null : l10n.exportFailure(failure),
    };
    final pages = documents.fold(
      0,
      (sum, document) => sum + document.pageCount,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (problem != null) ...[
          KoraStatusBanner(
            message: saving.saved == 0
                ? problem
                : l10n.documentsToPhotosPartly(
                    problem,
                    l10n.pagesToPhotosSaved(saving.saved),
                  ),
            tone: KoraTone.danger,
            icon: Icons.error_outline_rounded,
          ),
          SizedBox(height: tokens.spacing.md),
        ],
        Text(
          l10n.documentsToPhotosMessage(
            documents.length,
            l10n.libraryPages(pages),
          ),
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
