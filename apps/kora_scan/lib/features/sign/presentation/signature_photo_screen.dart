import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/features/capture/data/capture_providers.dart';
import 'package:kora_scan/features/sign/domain/saved_signature.dart';
import 'package:kora_scan/features/sign/domain/signature_photo.dart';
import 'package:kora_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:kora_scan/features/sign/presentation/signature_photo_blocked.dart';
import 'package:kora_scan/features/sign/presentation/signature_photo_controller.dart';
import 'package:kora_scan/features/sign/presentation/signature_photo_review.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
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
    return KoraScaffold(
      title: l10n.signaturePhotoTitle,
      banner: reviewing && failure != null
          ? KoraStatusBanner(
              message: l10n.signFailure(failure),
              tone: KoraTone.danger,
            )
          : null,
      primaryAction: reviewing
          ? KoraButton(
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
    final tokens = context.kora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraStatusBanner(
          message: failed
              ? l10n.signaturePhotoShotFailed
              : l10n.signaturePhotoAim,
          tone: failed ? KoraTone.danger : KoraTone.neutral,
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
          child: KoraShutter(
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
