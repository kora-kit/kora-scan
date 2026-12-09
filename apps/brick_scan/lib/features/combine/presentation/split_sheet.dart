import 'package:brick_scan/features/combine/presentation/combine_controller.dart';
import 'package:brick_scan/features/combine/presentation/combine_failure_text.dart';
import 'package:brick_scan/features/combine/presentation/combine_working.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SplitSheet extends StatelessWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).splitTitle,
        builder: (_) => SplitSheet(document: document),
      );

  @override
  Widget build(BuildContext context) => _SplitForm(document: document);
}

class _SplitForm extends ConsumerStatefulWidget {
  const new({required this.document});

  final ScanDocument document;

  @override
  ConsumerState<_SplitForm> createState() => _SplitFormState();
}

class _SplitFormState extends ConsumerState<_SplitForm> {
  final _ranges = TextEditingController();

  @override
  void dispose() {
    _ranges.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final document = widget.document;
    await ref
        .read(combineControllerProvider(document.id).notifier)
        .split(
          ranges: _ranges.text,
          pageCount: document.pageCount,
          base: document.title,
          title: l10n.splitPartTitle,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = combineControllerProvider(widget.document.id);
    ref.listen(provider, (_, next) {
      if (next.phase == CombinePhase.done) Navigator.of(context).pop();
    });
    final combine = ref.watch(provider);
    if (combine.phase == CombinePhase.running) {
      return CombineWorking(
        label: l10n.combineWorking,
        done: combine.done,
        total: combine.total,
        cancelling: combine.cancelling,
        onCancel: ref.read(provider.notifier).cancel,
      );
    }
    final failure = combine.failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.splitRangesLabel,
          hint: l10n.splitRangesHint(widget.document.pageCount),
          controller: _ranges,
          errorText: failure == null ? null : l10n.combineFailure(failure),
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: context.brick.spacing.lg),
        BrickButton(
          label: l10n.splitAction,
          icon: Icons.call_split,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
