import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class CaptureGuideChips extends StatelessWidget {
  const new({
    required this.guide,
    required this.guides,
    required this.onChanged,
    super.key,
  });

  final CaptureGuide guide;
  final List<CaptureGuide> guides;
  final ValueChanged<CaptureGuide>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.captureGuideLabel,
      child: Center(
        child: BrickPillBar<CaptureGuide>(
          pills: [
            for (final value in guides)
              BrickPill(
                value: value,
                label: l10n.captureGuide(value),
                icon: switch (value) {
                  CaptureGuide.document => Icons.description_outlined,
                  CaptureGuide.idCard => Icons.badge_outlined,
                  CaptureGuide.book => Icons.menu_book_outlined,
                  CaptureGuide.businessCard => Icons.contact_mail_outlined,
                },
              ),
          ],
          selected: guide,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class CaptureGuideName extends StatelessWidget {
  const new({required this.guide, super.key});

  final CaptureGuide guide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Semantics(
      container: true,
      label: l10n.captureGuideLabel,
      value: l10n.captureGuide(guide),
      child: ExcludeSemantics(
        child: Text(
          l10n.captureGuide(guide),
          textAlign: TextAlign.center,
          style: tokens.typography.label.copyWith(color: tokens.colors.muted),
        ),
      ),
    );
  }
}

class CaptureSwitches extends StatelessWidget {
  const new({
    required this.settings,
    required this.showSession,
    required this.onAuto,
    required this.onSession,
    super.key,
  });

  final CaptureSettings settings;
  final bool showSession;
  final ValueChanged<bool> onAuto;
  final ValueChanged<bool> onSession;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final separate = settings.session == SessionMode.perCapture;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: spacing.sm,
      runSpacing: spacing.xs,
      children: [
        _PillToggle(
          label: l10n.captureAutoShort,
          semantics: l10n.captureAutoSwitch,
          icon: Icons.motion_photos_auto_outlined,
          on: settings.autoCapture,
          onChanged: onAuto,
        ),
        if (showSession)
          _PillToggle(
            label: l10n.captureSessionShort,
            semantics: l10n.captureSessionSwitch,
            icon: Icons.library_add_outlined,
            on: separate,
            onChanged: onSession,
          ),
      ],
    );
  }
}

class _PillToggle extends StatelessWidget {
  const new({
    required this.label,
    required this.semantics,
    required this.icon,
    required this.on,
    required this.onChanged,
  });

  final String label;
  final String semantics;
  final IconData icon;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      button: true,
      label: semantics,
      excludeSemantics: true,
      onTap: () => onChanged(!on),
      child: BrickChip(
        label: label,
        icon: icon,
        selected: on,
        onTap: () => onChanged(!on),
      ),
    );
  }
}
