import 'package:brick_scan/features/document_view/domain/title_rules.dart';
import 'package:brick_scan/features/document_view/presentation/document_undo.dart';
import 'package:brick_scan/features/document_view/presentation/view_settings.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/title_choice_chips.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentTitleSheet extends ConsumerStatefulWidget {
  const new({required this.document, this.suggestion, super.key});

  final ScanDocument document;
  final String? suggestion;

  static Future<void> show(
    BuildContext context,
    ScanDocument document, {
    String? suggestion,
  }) => BrickBottomSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context).documentRenameTitle,
    builder: (_) =>
        DocumentTitleSheet(document: document, suggestion: suggestion),
  );

  @override
  ConsumerState<DocumentTitleSheet> createState() => _DocumentTitleSheetState();
}

class _DocumentTitleSheetState extends ConsumerState<DocumentTitleSheet> {
  late final _title =
      TextEditingController(text: widget.suggestion ?? widget.document.title)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: (widget.suggestion ?? widget.document.title).length,
        );
  DocumentFailure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  bool get _changed => _title.text.trim() != widget.document.title;

  bool get _ready => titleProblem(_title.text) == null && _changed && !_saving;

  Future<void> _submit() async {
    if (!_ready) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final id = widget.document.id;
    final before = widget.document.title;
    final controller = ref.read(documentControllerProvider(id).notifier);
    final failure = await controller.rename(_title.text);
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _failure = failure;
        _saving = false;
      });
      return;
    }
    await ref.read(hiddenSuggestionsProvider.notifier).hide(id);
    ref
        .read(documentUndoProvider(id).notifier)
        .offer(l10n.documentRenamed, () => controller.rename(before));
    if (mounted) Navigator.of(context).pop();
  }

  String? _problem(AppLocalizations l10n) {
    final failure = _failure;
    if (failure != null) return l10n.documentFailure(failure);
    return switch (titleProblem(_title.text)) {
      TitleProblem.empty => l10n.documentTitleEmpty,
      TitleProblem.tooLong => l10n.documentTitleTooLong,
      null => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.documentTitleLabel,
          hint: l10n.documentTitleHint,
          controller: _title,
          autofocus: true,
          clearLabel: l10n.documentTitleClear,
          errorText: _problem(l10n),
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _failure = null),
          onSubmitted: (_) => _submit(),
        ),
        TitleChoiceChips(
          documentId: widget.document.id,
          chosen: _title.text.trim(),
          onPicked: (title) => setState(() {
            _title.text = title;
            _failure = null;
          }),
        ),
        SizedBox(height: spacing.md),
        BrickButton(
          label: l10n.documentRenameSave,
          loading: _saving,
          expand: true,
          onPressed: _ready ? _submit : null,
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.documentRenameCancel,
          variant: BrickButtonVariant.quiet,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
