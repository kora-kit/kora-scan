import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:brick_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:brick_scan/features/sign/presentation/signature_photo_blocked.dart';
import 'package:brick_scan/features/sign/presentation/signature_photo_controller.dart';
import 'package:brick_scan/features/sign/presentation/signature_photo_review.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SignaturePhotoScreen extends ConsumerWidget {
  const new({required this.source, super.key});

  final PhotoSource source;

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final saved = await ref
        .read(signaturePhotoControllerProvider(source).notifier)
        .save();
    if (saved != null && context.mounted) {
      context.pop<PickedSignature>(PickedSaved(saved));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = signaturePhotoControllerProvider(source);
    final photo = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final lifted = photo.lifted;
    final reviewing = photo.phase == PhotoPhase.review && lifted != null;
    final failure = photo.failure;
    return BrickScaffold(
      title: l10n.signaturePhotoTitle,
      banner: reviewing && failure != null
          ? BrickStatusBanner(
              message: l10n.signFailure(failure),
              tone: BrickTone.danger,
            )
          : null,
      primaryAction: reviewing
          ? BrickButton(
              label: l10n.signaturePhotoSave,
              expand: true,
              loading: photo.saving,
              onPressed: photo.canSave ? () => _save(context, ref) : null,
            )
          : null,
      body: reviewing
          ? SignaturePhotoReview(source: source, lifted: lifted)
          : photo.phase == PhotoPhase.aiming
          ? _Aim(
              busy: photo.busy,
              failed: photo.shotFailed,
              onShoot: controller.shoot,
            )
          : SignaturePhotoBlocked(
              photo: photo,
              onAllow: controller.allowCamera,
              onRetry: controller.retryCamera,
              onChoose: controller.choose,
              onAgain: controller.again,
            ),
    );
  }
}

class _Aim extends ConsumerWidget {
  const new({required this.busy, required this.failed, required this.onShoot});

  final bool busy;
  final bool failed;
  final VoidCallback onShoot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: failed
              ? l10n.signaturePhotoShotFailed
              : l10n.signaturePhotoAim,
          tone: failed ? BrickTone.danger : BrickTone.neutral,
        ),
        SizedBox(height: tokens.spacing.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: tokens.radius.card,
            child: Center(child: ref.watch(pageCameraProvider).preview()),
          ),
        ),
        SizedBox(height: tokens.spacing.sm),
        Center(
          child: BrickShutter(
            label: l10n.signaturePhotoShutter,
            showLabel: false,
            busy: busy,
            onPressed: busy ? null : onShoot,
          ),
        ),
        SizedBox(height: tokens.spacing.sm),
      ],
    );
  }
}
