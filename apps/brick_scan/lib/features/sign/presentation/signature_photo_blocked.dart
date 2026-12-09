import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:brick_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:brick_scan/features/sign/presentation/signature_photo_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class SignaturePhotoBlocked extends StatelessWidget {
  const new({
    required this.photo,
    required this.onAllow,
    required this.onRetry,
    required this.onChoose,
    required this.onAgain,
    super.key,
  });

  final SignaturePhotoState photo;
  final VoidCallback onAllow;
  final VoidCallback onRetry;
  final VoidCallback onChoose;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = photo.failure;
    final again = photo.source == PhotoSource.camera
        ? l10n.signaturePhotoRetake
        : l10n.signaturePhotoChooseAnother;
    return switch (photo.phase) {
      PhotoPhase.starting => Center(
        child: BrickProgress(label: l10n.signaturePhotoOpening, spinner: true),
      ),
      PhotoPhase.choosing ||
      PhotoPhase.lifting ||
      PhotoPhase.aiming ||
      PhotoPhase.review => Center(
        child: BrickProgress(label: l10n.signaturePhotoLifting, spinner: true),
      ),
      PhotoPhase.explaining => BrickEmptyState(
        icon: Icons.photo_camera_outlined,
        title: l10n.signaturePhotoIntroTitle,
        message: l10n.signaturePhotoIntroMessage,
        action: _Choices(
          primary: l10n.signaturePhotoIntroContinue,
          onPrimary: onAllow,
          onChoose: onChoose,
        ),
      ),
      PhotoPhase.denied => BrickEmptyState(
        icon: Icons.no_photography_outlined,
        title: l10n.signaturePhotoDeniedTitle,
        message: l10n.signaturePhotoDeniedMessage,
        action: _Choices(
          primary: l10n.signaturePhotoTryAgain,
          onPrimary: onRetry,
          onChoose: onChoose,
        ),
      ),
      PhotoPhase.unavailable => BrickEmptyState(
        icon: Icons.no_photography_outlined,
        title: l10n.signaturePhotoUnavailableTitle,
        message: l10n.signaturePhotoUnavailableMessage,
        action: _Choices(onChoose: onChoose),
      ),
      PhotoPhase.nothingChosen => BrickEmptyState(
        icon: Icons.image_outlined,
        title: l10n.signaturePhotoNothingChosen,
        action: _Choices(onChoose: onChoose),
      ),
      PhotoPhase.failed => BrickEmptyState(
        icon: Icons.error_outline,
        title: failure == null
            ? l10n.signPhotoUnreadable
            : l10n.signFailure(failure),
        action: BrickButton(label: again, expand: true, onPressed: onAgain),
      ),
    };
  }
}

class _Choices extends StatelessWidget {
  const new({required this.onChoose, this.primary, this.onPrimary});

  final String? primary;
  final VoidCallback? onPrimary;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = this.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (primary != null) ...[
          BrickButton(label: primary, expand: true, onPressed: onPrimary),
          SizedBox(height: context.brick.spacing.sm),
        ],
        BrickButton(
          label: l10n.signaturePhotoChoose,
          icon: Icons.image_outlined,
          variant: primary == null
              ? BrickButtonVariant.primary
              : BrickButtonVariant.secondary,
          expand: true,
          onPressed: onChoose,
        ),
      ],
    );
  }
}
