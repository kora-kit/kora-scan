import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/sign/domain/saved_signature.dart';
import 'package:kora_scan/features/sign/domain/signature_photo.dart';
import 'package:kora_scan/features/sign/presentation/signature_library.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

const double _tileAspect = 3;

class SignaturePickerSheet extends ConsumerWidget {
  const new({super.key});

  static Future<PickedSignature?> show(BuildContext context) =>
      KoraBottomSheet.show<PickedSignature>(
        context: context,
        title: AppLocalizations.of(context).signaturePickTitle,
        builder: (_) => const SignaturePickerSheet(),
      );

  Future<void> _draw(BuildContext context) async {
    final drawn = await context.push<PickedSignature>(AppRoutes.signaturePad);
    if (drawn != null && context.mounted) Navigator.of(context).pop(drawn);
  }

  Future<void> _fromPhoto(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final source = await KoraActionSheet.show<PhotoSource>(
      context: context,
      title: l10n.signaturePhotoSourceTitle,
      message: l10n.signaturePhotoSourceMessage,
      cancelLabel: l10n.signaturePadCancel,
      actions: [
        KoraSheetAction(
          value: PhotoSource.camera,
          label: l10n.signaturePhotoTake,
          icon: Icons.photo_camera_outlined,
        ),
        KoraSheetAction(
          value: PhotoSource.image,
          label: l10n.signaturePhotoChoose,
          icon: Icons.image_outlined,
        ),
      ],
    );
    if (source == null || !context.mounted) return;
    final lifted = await context.push<PickedSignature>(
      AppRoutes.signaturePhotoLocation(source.name),
    );
    if (lifted != null && context.mounted) Navigator.of(context).pop(lifted);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavedSignature signature,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await KoraConfirmSheet.show(
      context: context,
      title: l10n.signatureDeleteTitle,
      message: l10n.signatureDeleteMessage,
      confirmLabel: l10n.signatureDelete,
      cancelLabel: l10n.documentKeep,
    );
    if (!confirmed) return;
    await ref.read(signatureLibraryProvider.notifier).delete(signature.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = switch (ref.watch(signatureLibraryProvider).value) {
      Ok(:final value) => value,
      _ => const <SavedSignature>[],
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (saved.isNotEmpty) ...[
          Text(l10n.signatureSavedHint, style: context.kora.typography.caption),
          SizedBox(height: context.kora.spacing.sm),
          KoraTileGrid<SavedSignature>(
            items: saved,
            keyOf: (signature) => signature.id,
            labelOf: (_) => l10n.signatureSavedLabel,
            aspectRatio: _tileAspect,
            shrinkWrap: true,
            tileBuilder: (_, signature) => _InkTile(signature: signature),
            onOpen: (signature) =>
                Navigator.of(context).pop(PickedSaved(signature)),
            onToggle: (signature) => _delete(context, ref, signature),
          ),
          SizedBox(height: context.kora.spacing.md),
        ],
        KoraButton(
          label: l10n.signatureDraw,
          icon: Icons.draw_outlined,
          variant: saved.isEmpty
              ? KoraButtonVariant.primary
              : KoraButtonVariant.secondary,
          expand: true,
          onPressed: () => _draw(context),
        ),
        SizedBox(height: context.kora.spacing.sm),
        KoraButton(
          label: l10n.signatureFromPhoto,
          icon: Icons.add_a_photo_outlined,
          variant: KoraButtonVariant.secondary,
          expand: true,
          onPressed: () => _fromPhoto(context),
        ),
      ],
    );
  }
}

class _InkTile extends ConsumerWidget {
  const new({required this.signature});

  final SavedSignature signature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = ref.watch(signatureInkProvider(signature.id)).value;
    return KoraMediaTile(
      placeholderIcon: Icons.draw_outlined,
      image: switch (ink) {
        Ok(:final value) => MemoryImage(value),
        _ => null,
      },
    );
  }
}
