import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/combine/domain/merge_plan.dart';
import 'package:kora_scan/features/combine/domain/split_plan.dart';
import 'package:kora_scan/features/combine/presentation/combine_failure_text.dart';
import 'package:kora_scan/features/combine/presentation/combine_working.dart';
import 'package:kora_scan/features/combine/presentation/merge_body.dart';
import 'package:kora_scan/features/combine/presentation/merge_candidates.dart';
import 'package:kora_scan/features/combine/presentation/merge_controller.dart';
import 'package:kora_scan/features/combine/presentation/merge_footer.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class MergeScreen extends ConsumerStatefulWidget {
  const new({required this.seed, super.key});

  final String seed;

  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> {
  final _title = TextEditingController();
  bool _titleTouched = false;

  MergeControllerProvider get _provider => mergeControllerProvider(widget.seed);

  @override
  void initState() {
    super.initState();
    _title.addListener(() {
      if (_titleTouched) setState(() {});
    });
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _prefillTitle(String firstTitle) {
    if (_titleTouched) return;
    _title.text = fitTitle(
      firstTitle,
      AppLocalizations.of(context).mergeDefaultTitle,
    );
    _titleTouched = true;
  }

  Future<void> _leave() async {
    final merge = ref.read(_provider);
    final controller = ref.read(_provider.notifier);
    if (merge.phase == MergePhase.running) {
      await controller.cancel();
      return;
    }
    if (merge.step == MergeStep.order) return controller.back();
    if (controller.changed) {
      final l10n = AppLocalizations.of(context);
      final discard = await KoraConfirmSheet.show(
        context: context,
        title: l10n.exportMergeDiscardTitle,
        message: l10n.exportMergeDiscardMessage,
        confirmLabel: l10n.exportDiscard,
        cancelLabel: l10n.exportKeepEditing,
      );
      if (!discard || !mounted) return;
    }
    if (mounted) context.pop();
  }

  void _finished(MergeState next) {
    final id = next.createdId;
    if (id == null) return;
    KoraToast.show(
      context,
      message: AppLocalizations.of(context).exportMergeDone,
      tone: KoraTone.success,
      live: true,
    );
    context.pushReplacement(AppRoutes.documentPath(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(_provider, (previous, next) {
      if (next.phase == MergePhase.done && previous?.phase != MergePhase.done) {
        _finished(next);
      }
    });
    final merge = ref.watch(_provider);
    final candidates = ref.watch(mergeCandidatesProvider);
    final known = switch (candidates) {
      AsyncData(value: Ok(:final value)) => documentsById(value),
      _ => const <String, Never>{},
    };
    final failure = merge.failure;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: KoraScaffold(
        title: l10n.exportMergeTitle,
        actions: [
          KoraIconButton(
            icon: Icons.close_rounded,
            label: l10n.exportMergeClose,
            onPressed: _leave,
          ),
        ],
        padded: false,
        banner: failure == null
            ? null
            : KoraStatusBanner(
                message: l10n.combineFailure(failure),
                tone: KoraTone.danger,
              ),
        primaryAction: merge.phase == MergePhase.running
            ? null
            : MergeFooter(
                merge: merge,
                known: known,
                title: _title.text,
                onNext: () {
                  final first = known[merge.chosen.first];
                  if (first != null) _prefillTitle(first.title);
                  ref.read(_provider.notifier).next();
                },
                onMerge: (folderId) => ref
                    .read(_provider.notifier)
                    .merge(title: _title.text.trim(), folderId: folderId),
              ),
        body: merge.phase == MergePhase.running
            ? CombineWorking(
                label: l10n.exportMergeWorking,
                done: merge.done,
                total: merge.total,
                cancelling: merge.cancelling,
                onCancel: ref.read(_provider.notifier).cancel,
              )
            : MergeBody(
                seed: widget.seed,
                candidates: candidates,
                title: _title,
              ),
      ),
    );
  }
}
