import 'package:brick_scan/features/flatten/presentation/flatten_all_controller.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FlattenAllScreen extends ConsumerWidget {
  const new({required this.documentId, super.key});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = flattenAllControllerProvider(documentId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final failure = state.failure;
    final outcome = state.outcome;
    final spacing = context.brick.spacing;
    return BrickScaffold(
      title: l10n.flattenAllTitle,
      primaryAction: state.running
          ? null
          : BrickButton(
              label: l10n.flattenAllStart,
              icon: Icons.waves_outlined,
              expand: true,
              onPressed: () => controller.run(on: true),
            ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrickStatusBanner(
              message: failure != null
                  ? l10n.flattenFailure(failure)
                  : l10n.flattenAllHint,
              tone: failure == null ? BrickTone.neutral : BrickTone.danger,
              icon: failure == null ? Icons.info_outline : Icons.error_outline,
            ),
            SizedBox(height: spacing.md),
            if (state.running)
              BrickProgress(
                label: l10n.flattenAllProgress(state.done, state.total),
                value: state.total == 0 ? null : state.done / state.total,
                cancelLabel: l10n.flattenAllCancel,
                onCancel: state.cancelling ? null : controller.cancel,
              ),
            if (outcome != null) _Outcome(outcome: outcome),
            if (!state.running) ...[
              SizedBox(height: spacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BrickButton(
                  label: l10n.flattenAllStop,
                  icon: Icons.undo,
                  variant: BrickButtonVariant.quiet,
                  onPressed: () => controller.run(on: false),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Outcome extends StatelessWidget {
  const new({required this.outcome});

  final FlattenAllOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final refused = outcome.refusedPages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: outcome.cancelled
              ? l10n.flattenAllCancelled(outcome.changed)
              : outcome.on
              ? l10n.flattenAllDone(outcome.changed)
              : l10n.flattenAllStopped(outcome.changed),
          tone: outcome.cancelled ? BrickTone.warning : BrickTone.success,
          icon: outcome.cancelled
              ? Icons.warning_amber_outlined
              : Icons.check_circle_outline,
        ),
        if (refused.isNotEmpty) ...[
          SizedBox(height: spacing.sm),
          BrickStatusBanner(
            message: l10n.flattenAllRefused(
              refused.length,
              refused.join(l10n.flattenPageSeparator),
            ),
            tone: BrickTone.warning,
            icon: Icons.warning_amber_outlined,
          ),
        ],
      ],
    );
  }
}
