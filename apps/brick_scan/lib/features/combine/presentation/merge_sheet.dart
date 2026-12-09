import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/presentation/combine_controller.dart';
import 'package:brick_scan/features/combine/presentation/combine_failure_text.dart';
import 'package:brick_scan/features/combine/presentation/combine_working.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/unlock/presentation/unlock_offer.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class MergeSheet extends StatelessWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).mergeTitle,
        builder: (_) => MergeSheet(document: document),
      );

  @override
  Widget build(BuildContext context) =>
      UnlockGate(child: _MergeForm(document: document));
}

class _MergeForm extends ConsumerStatefulWidget {
  const new({required this.document});

  final ScanDocument document;

  @override
  ConsumerState<_MergeForm> createState() => _MergeFormState();
}

class _MergeFormState extends ConsumerState<_MergeForm> {
  late final _title = TextEditingController(
    text: AppLocalizations.of(context).mergeDefaultTitle(widget.document.title),
  );
  final _chosen = <String>[];

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _toggle(String id) => setState(() {
    if (!_chosen.remove(id)) _chosen.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = combineControllerProvider(widget.document.id);
    ref.listen(provider, (_, next) {
      if (next.phase == CombinePhase.done) Navigator.of(context).pop();
    });
    final combine = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    if (combine.phase == CombinePhase.running) {
      return CombineWorking(combine: combine, onCancel: controller.cancel);
    }
    final failure = combine.failure;
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          BrickStatusBanner(
            message: l10n.combineFailure(failure),
            tone: BrickTone.danger,
            icon: Icons.error_outline,
          ),
          SizedBox(height: spacing.md),
        ],
        _Candidates(
          document: widget.document,
          chosen: _chosen,
          onToggle: _toggle,
        ),
        SizedBox(height: spacing.md),
        BrickInput(label: l10n.documentTitleLabel, controller: _title),
        SizedBox(height: spacing.lg),
        BrickButton(
          label: l10n.mergeAction,
          icon: Icons.merge_type,
          expand: true,
          onPressed: _chosen.isEmpty
              ? null
              : () => controller.merge(
                  otherIds: List.of(_chosen),
                  folderId: widget.document.folderId,
                  title: _title.text,
                ),
        ),
      ],
    );
  }
}

class _Candidates extends ConsumerWidget {
  const new({
    required this.document,
    required this.chosen,
    required this.onToggle,
  });

  final ScanDocument document;
  final List<String> chosen;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final listed = ref.watch(
      folderDocumentsControllerProvider(document.folderId),
    );
    final others = switch (listed.value) {
      Ok(:final value) => [
        for (final other in value)
          if (other.id != document.id) other,
      ],
      _ => const <ScanDocument>[],
    };
    if (others.isEmpty) {
      return BrickEmptyState(
        icon: Icons.description_outlined,
        title: l10n.mergeNothingTitle,
        message: l10n.mergeNothingMessage,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final other in others)
          _Candidate(
            document: other,
            order: chosen.indexOf(other.id),
            onTap: () => onToggle(other.id),
          ),
      ],
    );
  }
}

class _Candidate extends StatelessWidget {
  const new({required this.document, required this.order, required this.onTap});

  final ScanDocument document;
  final int order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picked = order >= 0;
    return Semantics(
      selected: picked,
      child: BrickListItem(
        title: document.title,
        subtitle: picked
            ? l10n.mergeOrder(order + 2)
            : l10n.documentsPageCount(document.pageCount),
        icon: picked ? Icons.check_circle : Icons.radio_button_unchecked,
        onTap: onTap,
      ),
    );
  }
}
