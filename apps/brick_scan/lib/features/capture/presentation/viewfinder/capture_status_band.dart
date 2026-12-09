import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/hint_tracker.dart';
import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/presentation/capture_state.dart';
import 'package:brick_scan/features/capture/presentation/capture_text.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class CaptureStatusBand extends StatelessWidget {
  const new({
    required this.capture,
    required this.settings,
    required this.live,
    super.key,
  });

  final CaptureState capture;
  final CaptureSettings settings;
  final LiveView live;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = capture.failure;
    final hint = live.hint;
    final retaking = capture.retaking;
    final status = live.status;
    final message = switch (capture) {
      _ when failure != null => (
        l10n.captureFailure(failure),
        BrickTone.danger,
        Icons.error_outline_rounded,
      ),
      _ when capture.full => (
        l10n.captureFull,
        BrickTone.warning,
        Icons.inventory_2_outlined,
      ),
      _ when retaking != null => (
        l10n.captureRetakeBanner(retaking + 1),
        BrickTone.warning,
        Icons.replay_rounded,
      ),
      CaptureState(note: CaptureNote.intro) => (
        l10n.captureNoteIntro,
        BrickTone.neutral,
        Icons.auto_awesome_rounded,
      ),
      CaptureState(note: CaptureNote.guideOn) => (
        l10n.captureNoteGuideOn(l10n.captureGuide(settings.guide)),
        BrickTone.neutral,
        Icons.crop_free_rounded,
      ),
      CaptureState(note: CaptureNote.sessionLater) => (
        l10n.captureNoteSessionLater,
        BrickTone.neutral,
        Icons.info_outline_rounded,
      ),
      CaptureState(note: CaptureNote.autoLight) => (
        l10n.captureNoteAutoLight,
        BrickTone.neutral,
        Icons.flash_auto_rounded,
      ),
      _ when hint != null => (
        l10n.captureHint(hint),
        hint == CaptureHint.dark || hint == CaptureHint.glare
            ? BrickTone.warning
            : BrickTone.neutral,
        Icons.lightbulb_outline_rounded,
      ),
      _ when !settings.autoCapture => null,
      _ when status == OutlineStatus.steady => (
        l10n.captureHoldStill,
        BrickTone.success,
        Icons.check_circle_rounded,
      ),
      _ when status == OutlineStatus.found => (
        l10n.captureHoldStill,
        BrickTone.neutral,
        Icons.pan_tool_alt_outlined,
      ),
      _ when capture.items.isNotEmpty || capture.cardFront != null => (
        capture.cardFront == null
            ? l10n.captureNextPage
            : l10n.captureCardTurnOver,
        BrickTone.neutral,
        Icons.redo_rounded,
      ),
      _ => null,
    };
    return Semantics(
      container: true,
      child: AnimatedSwitcher(
        duration: context.brick.motion.standard,
        child: message == null
            ? const SizedBox.shrink()
            : BrickStatusChip(
                key: ValueKey(message.$1),
                label: message.$1,
                tone: message.$2,
                icon: message.$3,
                live: true,
              ),
      ),
    );
  }
}
