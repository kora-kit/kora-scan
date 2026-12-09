import 'package:brick_scan/features/document_view/domain/title_rules.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/editing/presentation/save_scan.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SaveNameField extends ConsumerStatefulWidget {
  const new({
    required this.documentIds,
    required this.document,
    required this.label,
    super.key,
  });

  final String documentIds;
  final ScanDocument document;
  final String label;

  @override
  ConsumerState<SaveNameField> createState() => _SaveNameFieldState();
}

class _SaveNameFieldState extends ConsumerState<SaveNameField> {
  late final _title = TextEditingController(text: widget.document.title);
  bool _edited = false;

  @override
  void didUpdateWidget(SaveNameField old) {
    super.didUpdateWidget(old);
    if (!_edited && widget.document.title != old.document.title) {
      _title.text = widget.document.title;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _changed(String text) {
    setState(() => _edited = true);
    ref
        .read(saveScanProvider(widget.documentIds).notifier)
        .retitle(widget.document.id, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = ref.watch(
      saveScanProvider(widget.documentIds)
          .select((save) => save.failures[widget.document.id]),
    );
    return BrickInput(
      label: widget.label,
      hint: l10n.documentTitleHint,
      controller: _title,
      textInputAction: TextInputAction.done,
      errorText: switch ((failure, titleProblem(_title.text))) {
        (final failure?, _) => l10n.documentFailure(failure),
        (null, TitleProblem.empty) => l10n.documentTitleEmpty,
        (null, TitleProblem.tooLong) => l10n.documentTitleTooLong,
        (null, null) => null,
      },
      onChanged: _changed,
    );
  }
}
