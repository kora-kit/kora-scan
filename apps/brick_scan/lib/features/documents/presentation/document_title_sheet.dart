import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/text/presentation/title_ideas.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentTitleSheet extends ConsumerStatefulWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) {
    return BrickBottomSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context).documentRenameTitle,
      builder: (_) => DocumentTitleSheet(document: document),
    );
  }

  @override
  ConsumerState<DocumentTitleSheet> createState() => _DocumentTitleSheetState();
}

class _DocumentTitleSheetState extends ConsumerState<DocumentTitleSheet> {
  late final _title = TextEditingController(text: widget.document.title);
  DocumentFailure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final failure = await ref
        .read(documentControllerProvider(widget.document.id).notifier)
        .rename(_title.text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _failure = failure;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.documentTitleLabel,
          controller: _title,
          errorText: failure == null ? null : l10n.documentFailure(failure),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        TitleIdeaChips(
          documentId: widget.document.id,
          onPicked: (title) => _title.text = title,
        ),
        SizedBox(height: context.brick.spacing.md),
        BrickButton(
          label: l10n.vaultSave,
          loading: _saving,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
