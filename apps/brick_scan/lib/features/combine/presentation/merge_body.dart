import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/merge_plan.dart';
import 'package:brick_scan/features/combine/presentation/combine_failure_text.dart';
import 'package:brick_scan/features/combine/presentation/merge_candidates.dart';
import 'package:brick_scan/features/combine/presentation/merge_choose_step.dart';
import 'package:brick_scan/features/combine/presentation/merge_controller.dart';
import 'package:brick_scan/features/combine/presentation/merge_order_pane.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class MergeBody extends ConsumerStatefulWidget {
  const new({
    required this.seed,
    required this.candidates,
    required this.title,
    super.key,
  });

  final String seed;
  final AsyncValue<Result<List<MergeGroup>, CombineFailure>> candidates;
  final TextEditingController title;

  @override
  ConsumerState<MergeBody> createState() => _MergeBodyState();
}

class _MergeBodyState extends ConsumerState<MergeBody> {
  String _query = '';

  BrickLoadState<List<MergeGroup>> get _load => switch (widget.candidates) {
    AsyncData(value: Ok(:final value)) => BrickLoaded(value),
    AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
    AsyncError(:final error) => BrickLoadFailed(error),
    _ => const BrickLoading(),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final merge = ref.watch(mergeControllerProvider(widget.seed));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.brick.spacing.page,
            vertical: context.brick.spacing.sm,
          ),
          child: BrickSteps(
            labels: [l10n.exportMergeStepChoose, l10n.exportMergeStepOrder],
            current: merge.step.index,
          ),
        ),
        Expanded(
          child: BrickAsyncView<List<MergeGroup>>(
            state: _load,
            isEmpty: (groups) => groups.isEmpty,
            empty: (_) => BrickEmptyState(
              icon: Icons.description_outlined,
              title: l10n.mergeNothingTitle,
              message: l10n.exportMergeNothingMessage,
            ),
            error: (_, failure) => BrickEmptyState(
              icon: Icons.error_outline_rounded,
              title: failure is CombineFailure
                  ? l10n.combineFailure(failure)
                  : l10n.exportMergeListUnavailable,
              action: BrickButton(
                label: l10n.exportTryAgain,
                onPressed: () => ref.invalidate(mergeCandidatesProvider),
              ),
            ),
            data: (_, groups) => switch (merge.step) {
              MergeStep.choose => _Choose(
                seed: widget.seed,
                groups: groups,
                query: _query,
                onQuery: (text) => setState(() => _query = text),
              ),
              MergeStep.order => MergeOrderPane(
                seed: widget.seed,
                groups: groups,
                title: widget.title,
              ),
            },
          ),
        ),
      ],
    );
  }
}

class _Choose extends ConsumerWidget {
  const new({
    required this.seed,
    required this.groups,
    required this.query,
    required this.onQuery,
  });

  final String seed;
  final List<MergeGroup> groups;
  final String query;
  final ValueChanged<String> onQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = mergeControllerProvider(seed);
    final matches = ref.watch(mergeMatchesProvider(query)).value;
    return MergeChooseStep(
      groups: filterGroups(groups, matches),
      chosen: ref.watch(provider).chosen,
      query: query,
      onQuery: onQuery,
      onToggle: ref.read(provider.notifier).toggle,
    );
  }
}
