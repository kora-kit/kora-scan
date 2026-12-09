import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_job.dart';
import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/presentation/export_image_options.dart';
import 'package:brick_scan/features/export/presentation/export_options_controller.dart';
import 'package:brick_scan/features/export/presentation/export_pdf_options.dart';
import 'package:brick_scan/features/export/presentation/export_text_options.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ExportOptionsList extends ConsumerWidget {
  const new({required this.seed, required this.items, super.key});

  final ExportSeed seed;
  final List<ExportJobItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.brick.spacing;
    final provider = exportOptionsControllerProvider(seed);
    final options = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormatChooser(
          selected: options.format,
          onChanged: (format) =>
              controller.update((o) => o.copyWith(format: format)),
        ),
        SizedBox(height: spacing.md),
        if (items.length == 1) ...[
          _NameField(
            title: items.single.title,
            format: options.format,
            typed: options.fileName,
            onChanged: (name) =>
                controller.update((o) => o.copyWith(fileName: name)),
          ),
          SizedBox(height: spacing.md),
        ],
        switch (options.format) {
          ExportFormat.pdf => ExportPdfOptions(seed: seed),
          ExportFormat.images => ExportImageOptions(seed: seed),
          ExportFormat.text ||
          ExportFormat.word => ExportTextOptions(seed: seed),
        },
      ],
    );
  }
}

class _FormatChooser extends StatelessWidget {
  const new({required this.selected, required this.onChanged});

  static const _largeText = 1.5;

  final ExportFormat selected;
  final ValueChanged<ExportFormat> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formats = [
      (ExportFormat.pdf, l10n.exportKindPdf, Icons.picture_as_pdf_outlined),
      (ExportFormat.images, l10n.exportFormatImages, Icons.image_outlined),
      (ExportFormat.text, l10n.exportKindText, Icons.notes_rounded),
      (ExportFormat.word, l10n.exportFormatWord, Icons.article_outlined),
    ];
    if (MediaQuery.textScalerOf(context).scale(1) >= _largeText) {
      return BrickRadioGroup<ExportFormat>(
        options: [
          for (final (value, label, icon) in formats)
            BrickRadioOption(value: value, title: label, icon: icon),
        ],
        value: selected,
        onChanged: onChanged,
      );
    }
    return BrickSegmentedChoice<ExportFormat>(
      segments: [
        for (final (value, label, icon) in formats)
          BrickSegment(value: value, label: label, icon: icon),
      ],
      selected: selected,
      onChanged: onChanged,
    );
  }
}

class _NameField extends StatefulWidget {
  const new({
    required this.title,
    required this.format,
    required this.typed,
    required this.onChanged,
  });

  final String title;
  final ExportFormat format;
  final String? typed;
  final ValueChanged<String> onChanged;

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final _controller = TextEditingController(
    text: widget.typed ?? exportBaseName(widget.title),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typed = widget.typed;
    final empty = typed != null && cleanFileName(typed) == null;
    return BrickInput(
      label: l10n.exportFileName,
      controller: _controller,
      hint: widget.format == ExportFormat.images
          ? l10n.exportFileNameStemHint
          : l10n.exportFileNameHint(widget.format.extension),
      errorText: empty ? l10n.exportFileNameEmpty : null,
      textInputAction: TextInputAction.done,
      onChanged: widget.onChanged,
    );
  }
}
