import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/sign/domain/signature_photo.dart';
import 'package:kora_scan/features/sign/presentation/ink_look.dart';
import 'package:kora_scan/features/sign/presentation/signature_crop_frame.dart';
import 'package:kora_scan/features/sign/presentation/signature_photo_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

const double _previewShare = 0.36;
const int _percent = 100;
const int _strengthSteps = 20;

class SignaturePhotoReview extends ConsumerWidget {
  const new({required this.source, required this.lifted, super.key});

  final PhotoSource source;
  final LiftedSignature lifted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final provider = signaturePhotoControllerProvider(source);
    final photo = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final locked = photo.saving;
    final gap = SizedBox(height: tokens.spacing.md);
    return ListView(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.md),
      children: [
        _PaperCard(
          maxHeight: MediaQuery.sizeOf(context).height * _previewShare,
          child: SignatureCropFrame(
            lifted: lifted,
            onTrim: locked ? null : controller.cropTo,
          ),
        ),
        SizedBox(height: tokens.spacing.xs),
        Semantics(
          liveRegion: true,
          child: Text(
            photo.busy
                ? l10n.signaturePhotoLifting
                : l10n.signaturePhotoCropHint,
            style: tokens.typography.caption.copyWith(
              color: tokens.colors.muted,
            ),
          ),
        ),
        gap,
        KoraSlider(
          label: l10n.signaturePhotoStrength,
          semanticLabel: l10n.signaturePhotoStrengthLabel,
          value: photo.strength,
          divisions: _strengthSteps,
          semanticValue: (value) =>
              l10n.signaturePhotoStrengthValue((value * _percent).round()),
          onChanged: locked ? null : controller.setStrength,
        ),
        gap,
        InkChoice(
          selected: photo.ink,
          onChanged: locked ? null : controller.setInk,
        ),
        gap,
        Wrap(
          spacing: tokens.spacing.sm,
          runSpacing: tokens.spacing.sm,
          children: [
            if (photo.crop != null)
              KoraButton(
                label: l10n.signaturePhotoCropReset,
                icon: Icons.crop_free_rounded,
                variant: KoraButtonVariant.secondary,
                size: KoraButtonSize.medium,
                onPressed: locked ? null : controller.resetCrop,
              ),
            KoraButton(
              label: photo.source == PhotoSource.camera
                  ? l10n.signaturePhotoRetake
                  : l10n.signaturePhotoChooseAnother,
              icon: photo.source == PhotoSource.camera
                  ? Icons.photo_camera_outlined
                  : Icons.image_outlined,
              variant: KoraButtonVariant.secondary,
              size: KoraButtonSize.medium,
              onPressed: locked ? null : controller.again,
            ),
          ],
        ),
      ],
    );
  }
}

class _PaperCard extends StatelessWidget {
  const new({required this.maxHeight, required this.child});

  final double maxHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: paperColors.surfaceRaised,
        border: Border.all(color: tokens.colors.outline),
        borderRadius: tokens.radius.card,
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xs),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Center(heightFactor: 1, child: child),
        ),
      ),
    );
  }
}
