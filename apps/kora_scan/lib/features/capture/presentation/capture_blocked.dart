import 'package:kora_scan/features/capture/presentation/capture_state.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class CaptureBlocked extends StatelessWidget {
  const new({
    required this.phase,
    required this.onContinue,
    required this.onRetry,
    required this.onImport,
    super.key,
  });

  final CapturePhase phase;
  final VoidCallback onContinue;
  final VoidCallback onRetry;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (phase) {
      CapturePhase.starting || CapturePhase.paused || CapturePhase.live =>
        Center(child: KoraProgress(label: l10n.captureOpening)),
      CapturePhase.explaining => KoraEmptyState(
        icon: Icons.photo_camera_outlined,
        title: l10n.captureIntroTitle,
        message: l10n.captureIntroMessage,
        action: _Choices(
          primary: l10n.captureIntroContinue,
          onPrimary: onContinue,
          onImport: onImport,
        ),
      ),
      CapturePhase.denied => KoraEmptyState(
        icon: Icons.no_photography_outlined,
        title: l10n.captureDeniedTitle,
        message: l10n.captureDeniedMessage,
        action: _Choices(
          primary: l10n.captureTryAgain,
          onPrimary: onRetry,
          onImport: onImport,
        ),
      ),
      CapturePhase.unavailable => KoraEmptyState(
        icon: Icons.no_photography_outlined,
        title: l10n.captureUnavailableTitle,
        message: l10n.captureUnavailableMessage,
        action: _Choices(onImport: onImport),
      ),
    };
  }
}

class _Choices extends StatelessWidget {
  const new({required this.onImport, this.primary, this.onPrimary});

  final String? primary;
  final VoidCallback? onPrimary;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final primary = this.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (primary != null) ...[
          KoraButton(label: primary, expand: true, onPressed: onPrimary),
          SizedBox(height: spacing.sm),
        ],
        KoraButton(
          label: l10n.captureImportInstead,
          icon: Icons.add_photo_alternate_outlined,
          variant: primary == null
              ? KoraButtonVariant.primary
              : KoraButtonVariant.outline,
          expand: true,
          onPressed: onImport,
        ),
      ],
    );
  }
}
