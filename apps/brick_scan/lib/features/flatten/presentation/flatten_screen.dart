import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_controller.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FlattenScreen extends ConsumerWidget {
  const new({required this.pageId, this.documentId, super.key});

  final String pageId;
  final String? documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = flattenControllerProvider(pageId, documentId: documentId);
    ref.listen(provider, (previous, next) {
      if (next.saved && !(previous?.saved ?? false)) {
        Navigator.of(context).maybePop();
      }
    });
    final flatten = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final shown = flatten.shown;
    final failure = flatten.failure;
    final spacing = context.brick.spacing;
    return BrickScaffold(
      title: l10n.flattenTitle,
      primaryAction: flatten.after == null
          ? null
          : BrickButton(
              label: l10n.flattenKeep,
              icon: Icons.check,
              expand: true,
              loading: flatten.working,
              onPressed: flatten.working ? null : controller.keep,
            ),
      body: !flatten.ready
          ? Center(child: BrickProgress(label: l10n.flattenLooking))
          : shown == null || flatten.after == null
          ? BrickEmptyState(
              icon: failure is FlattenNothingToGoBy
                  ? Icons.waves_outlined
                  : Icons.error_outline,
              title: l10n.flattenFailure(
                failure ?? const FlattenPageUnreadable(),
              ),
              message: failure is FlattenNothingToGoBy
                  ? l10n.flattenUnchanged
                  : null,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrickStatusBanner(
                  message: failure != null
                      ? l10n.flattenFailure(failure)
                      : l10n.flattenHint,
                  tone: failure == null ? BrickTone.neutral : BrickTone.danger,
                  icon: failure == null
                      ? Icons.info_outline
                      : Icons.error_outline,
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: spacing.sm),
                    child: Image.memory(
                      shown.bytes,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      semanticLabel: flatten.showBefore
                          ? l10n.flattenBeforeLabel
                          : l10n.flattenAfterLabel,
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BrickChip(
                    label: l10n.flattenShowBefore,
                    icon: Icons.compare_outlined,
                    selected: flatten.showBefore,
                    onTap: () =>
                        controller.compare(before: !flatten.showBefore),
                  ),
                ),
              ],
            ),
    );
  }
}
